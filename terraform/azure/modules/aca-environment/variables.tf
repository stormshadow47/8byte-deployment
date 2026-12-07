variable "project" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name (staging/production)"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace for monitoring"
  type        = string
}

variable "key_vault_name" {
  description = "Name of the Azure Key Vault for secrets"
  type        = string
  default     = null
}

variable "azure_client_id" {
  description = "Azure client ID for Key Vault access"
  type        = string
  default     = null
}

variable "azure_client_secret" {
  description = "Azure client secret for Key Vault access"
  type        = string
  default     = null
}

variable "secrets" {
  description = "Map of secret names to values"
  type        = map(string)
  default     = {}
}
