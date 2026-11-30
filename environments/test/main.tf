data "azurerm_subscription" "current" {}

locals {
  base_name   = "${var.name_prefix}-${var.environment}"
  common_tags = merge({
    environment = var.environment
    managed_by  = "terraform"
    project     = "azure-landing-zone"
  }, var.tags)
}

resource "azurerm_resource_group" "platform" {
  name     = "rg-${local.base_name}"
  location = var.location
  tags     = local.common_tags
}

module "network" {
  source              = "../../modules/network"
  name                = local.base_name
  location            = azurerm_resource_group.platform.location
  resource_group_name = azurerm_resource_group.platform.name
  address_space       = ["10.${var.environment == "dev" ? "41" : var.environment == "test" ? "42" : "43"}.0.0/16"]
  tags                = local.common_tags
}

module "compute" {
  source              = "../../modules/compute"
  count               = var.deploy_demo_vm ? 1 : 0
  name                = local.base_name
  location            = azurerm_resource_group.platform.location
  resource_group_name = azurerm_resource_group.platform.name
  subnet_id           = module.network.workload_subnet_id
  admin_username      = "azureuser"
  ssh_public_key      = var.ssh_public_key
  tags                = local.common_tags
}

resource "azurerm_role_assignment" "environment_contributor" {
  scope                = azurerm_resource_group.platform.id
  role_definition_name = "Contributor"
  principal_id         = var.admin_principal_object_id
}

resource "azurerm_policy_definition" "allowed_locations" {
  name         = "${local.base_name}-allowed-locations"
  policy_type  = "Custom"
  mode         = "All"
  display_name = "Allowed Azure locations"
  description  = "Audits or blocks resources created outside the approved Azure region."
  policy_rule  = jsonencode({
    if   = {
      field = "location"
      notIn = [var.location, "global"]
    }
    then = {
      effect = "[parameters('effect')]"
    }
  })

  parameters   = jsonencode({
    effect = {
      type          = "String"
      defaultValue  = "Audit"
      allowedValues = ["Audit", "Deny", "Disabled"]
    }
  })
}

resource "azurerm_policy_assignment" "allowed_locations" {
  name                 = "alz-location-${var.environment}"
  scope                = data.azurerm_subscription.current.id
  policy_definition_id = azurerm_policy_definition.allowed_locations.id
  display_name         = "Allowed locations - ${var.environment}"
  description          = "Location guardrail for the ${var.environment} environment."
  parameters           = jsonencode({
    effect = { value = var.allowed_location_effect }
  })
}

resource "azurerm_policy_definition" "required_tags" {
  name         = "${local.base_name}-required-tags"
  policy_type  = "Custom"
  mode         = "Indexed"
  display_name = "Require environment and owner tags"
  description  = "Audits or blocks resources that do not include the required environment and owner tags."

  policy_rule  = jsonencode({
    if   = {
      anyOf = [
        { field = "tags['environment']", exists = "false" },
        { field = "tags['owner']", exists = "false" }
      ]
    }
    then = { effect = "[parameters('effect')]" }
  })

  parameters   = jsonencode({
    effect = {
      type          = "String"
      defaultValue  = "Audit"
      allowedValues = ["Audit", "Deny", "Disabled"]
    }
  })
}

resource "azurerm_policy_assignment" "required_tags" {
  name                 = "alz-tags-${var.environment}"
  scope                = azurerm_resource_group.platform.id
  policy_definition_id = azurerm_policy_definition.required_tags.id
  display_name         = "Required tags - ${var.environment}"
  description          = "Checks baseline tags on resources in this environment."
  parameters           = jsonencode({
    effect = { value = var.required_tags_effect }
  })
}

resource "azurerm_log_analytics_workspace" "platform" {
  name                = "law-${local.base_name}"
  location            = azurerm_resource_group.platform.location
  resource_group_name = azurerm_resource_group.platform.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = local.common_tags
}

resource "azurerm_monitor_diagnostic_setting" "activity_log" {
  name                       = "diag-${local.base_name}-activity"
  target_resource_id         = data.azurerm_subscription.current.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.platform.id

  enabled_log {
    category = "Administrative"
  }

  enabled_log {
    category = "Policy"
  }

  enabled_log {
    category = "Security"
  }

  enabled_log {
    category = "ServiceHealth"
  }

  enabled_log {
    category = "Alert"
  }

  enabled_log {
    category = "Recommendation"
  }

  enabled_log {
    category = "ResourceHealth"
  }
}

resource "azurerm_consumption_budget_resource_group" "monthly" {
  name              = "budget-${local.base_name}"
  resource_group_id = azurerm_resource_group.platform.id
  amount            = var.monthly_budget_amount
  time_grain        = "Monthly"

  time_period {
    start_date = "2026-11-01T00:00:00Z"
    end_date   = "2035-12-31T00:00:00Z"
  }

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThan"
    threshold_type = "Actual"

    contact_emails = [var.budget_contact_email]
  }

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThan"
    threshold_type = "Forecasted"

    contact_emails = [var.budget_contact_email]
  }
}
