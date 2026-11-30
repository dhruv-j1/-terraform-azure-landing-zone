variable "subscription_id" {
  description = "Azure subscription for the state resources."
  type        = string
}

variable "location" {
  description = "Azure region for the state resource group."
  type        = string
  default     = "Central India"
}

variable "storage_account_name" {
  description = "Globally unique 3-24 character lowercase storage account name."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Use 3-24 lowercase letters or numbers."
  }
}
