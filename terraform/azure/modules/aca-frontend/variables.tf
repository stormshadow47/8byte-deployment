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

variable "container_app_environment_id" {
  description = "ID of the container app environment"
  type        = string
}

variable "acr_login_server" {
  description = "ACR login server URL"
  type        = string
}

variable "acr_id" {
  description = "ACR resource ID"
  type        = string
}

variable "image_name" {
  description = "Container image name"
  type        = string
}

variable "image_tag" {
  description = "Container image tag"
  type        = string
}

variable "container_port" {
  description = "Container port"
  type        = number
  default     = 3000
}

variable "cpu" {
  description = "CPU cores (0.25, 0.5, 1.0, 1.5, 2.0)"
  type        = number
  default     = 0.5
}

variable "memory" {
  description = "Memory in GB (0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0)"
  type        = string
  default     = "1.0Gi"
}

variable "min_replicas" {
  description = "Minimum number of replicas"
  type        = number
  default     = 1
}

variable "max_replicas" {
  description = "Maximum number of replicas"
  type        = number
  default     = 10
}

variable "ingress_external" {
  description = "Enable external ingress"
  type        = bool
  default     = true
}

variable "api_url" {
  description = "Backend API URL"
  type        = string
}

variable "node_env" {
  description = "Node environment"
  type        = string
  default     = "production"
}

variable "custom_domain_name" {
  description = "Custom domain name"
  type        = string
  default     = null
}

variable "certificate_id" {
  description = "Certificate ID for custom domain"
  type        = string
  default     = null
}
