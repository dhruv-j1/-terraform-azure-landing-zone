variable "subscription_id" {
  description = "Azure subscription used for this landing zone."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "Environment must be dev, test, or prod."
  }
}

variable "location" {
  description = "Azure region for the environment resources."
  type        = string
  default     = "Central India"
}

variable "name_prefix" {
  description = "Short prefix used in resource names."
  type        = string
  default     = "alz"
}

variable "admin_principal_object_id" {
  description = "Entra ID object ID receiving Contributor on the environment resource group."
  type        = string
}

variable "monthly_budget_amount" {
  description = "Monthly budget amount in the subscription billing currency."
  type        = number
  default     = 25
}

variable "budget_contact_email" {
  description = "Email address for budget notifications."
  type        = string
}

variable "deploy_demo_vm" {
  description = "Create the optional private Linux VM used to demonstrate the compute module."
  type        = bool
  default     = false
}

variable "ssh_public_key" {
  description = "SSH public key for the optional VM. Leave empty when deploy_demo_vm is false."
  type        = string
  default     = ""
}

variable "allowed_location_effect" {
  description = "Effect for the allowed-location policy assignment."
  type        = string
  default     = "Audit"
  validation {
    condition     = contains(["Audit", "Deny", "Disabled"], var.allowed_location_effect)
    error_message = "Use Audit, Deny, or Disabled."
  }
}

variable "required_tags_effect" {
  description = "Effect for the required-tags policy assignment."
  type        = string
  default     = "Audit"
  validation {
    condition     = contains(["Audit", "Deny", "Disabled"], var.required_tags_effect)
    error_message = "Use Audit, Deny, or Disabled."
  }
}

variable "tags" {
  description = "Tags applied to environment resources."
  type        = map(string)
  default     = {}
}
