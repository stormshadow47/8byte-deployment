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

variable "vnet_address_space" {
  description = "VNet address space"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "private_subnet_address_prefixes" {
  description = "Private subnet address prefixes"
  type        = list(string)
  default     = ["10.0.1.0/24"]
}

variable "database_subnet_address_prefixes" {
  description = "Database subnet address prefixes"
  type        = list(string)
  default     = ["10.0.2.0/24"]
}
