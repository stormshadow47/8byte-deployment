variable "project" {
  description = "Project name"
  type        = string
  default     = "todoapp"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "eastus"
}

variable "image_tag" {
  description = "Docker image tag"
  type        = string
}

variable "frontend_cpu" {
  description = "Frontend CPU cores"
  type        = number
  default     = 1.0
}

variable "frontend_memory" {
  description = "Frontend memory"
  type        = string
  default     = "2.0Gi"
}

variable "frontend_min_replicas" {
  description = "Frontend minimum replicas"
  type        = number
  default     = 2
}

variable "frontend_max_replicas" {
  description = "Frontend maximum replicas"
  type        = number
  default     = 10
}

variable "backend_cpu" {
  description = "Backend CPU cores"
  type        = number
  default     = 1.0
}

variable "backend_memory" {
  description = "Backend memory"
  type        = string
  default     = "2.0Gi"
}

variable "backend_min_replicas" {
  description = "Backend minimum replicas"
  type        = number
  default     = 2
}

variable "backend_max_replicas" {
  description = "Backend maximum replicas"
  type        = number
  default     = 10
}

variable "db_username" {
  description = "Database username"
  type        = string
  default     = "todo_admin"
}

variable "db_sku_name" {
  description = "Database SKU"
  type        = string
  default     = "B_Standard_B2ms"
}

variable "db_storage_mb" {
  description = "Database storage in MB"
  type        = number
  default     = 131072
}

variable "db_version" {
  description = "PostgreSQL version"
  type        = string
  default     = "14"
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "tododb"
}

variable "cors_origins" {
  description = "CORS origins"
  type        = string
  default     = "https://*.azurecontainerapps.io"
}

variable "database_url" {
  description = "External database connection URL (e.g., Supabase, Neon)"
  type        = string
  default     = ""
}

variable "custom_domain_name" {
  description = "Custom domain name for frontend"
  type        = string
  default     = null
}

variable "certificate_id" {
  description = "Certificate ID for custom domain"
  type        = string
  default     = null
}

variable "secrets" {
  description = "Additional secrets for backend"
  type        = map(string)
  default     = {}
}

variable "terraform_state_resource_group" {
  description = "Terraform state resource group"
  type        = string
}

variable "terraform_state_storage_account" {
  description = "Terraform state storage account"
  type        = string
}

variable "terraform_state_container" {
  description = "Terraform state container"
  type        = string
  default     = "terraform-state"
}
