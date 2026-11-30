terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "REPLACE_WITH_STATE_STORAGE_ACCOUNT"
    container_name       = "tfstate"
    key                  = "landing-zone/prod.tfstate"
    use_azuread_auth     = true
  }
}
