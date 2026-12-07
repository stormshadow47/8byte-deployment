terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "todoapp-staging-rg"
    storage_account_name = "todoapptfstate1796651133"
    container_name       = "tfstate"
    key                  = "staging.tfstate"
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "this" {
  name     = "${var.project}-${var.environment}-rg"
  location = var.location

  tags = {
    Name        = "${var.project}-${var.environment}-rg"
    Environment = var.environment
    Project     = var.project
  }
}

resource "random_password" "database_password" {
  length  = 32
  special = true
}

resource "azurerm_log_analytics_workspace" "this" {
  name                = "${var.project}-${var.environment}-logs"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  retention_in_days   = 30

  tags = {
    Name        = "${var.project}-${var.environment}-logs"
    Environment = var.environment
    Project     = var.project
  }
}

module "network" {
  source = "../../modules/network"

  project             = var.project
  environment         = var.environment
  resource_group_name  = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
}

# PostgreSQL module disabled - subscription doesn't support Azure PostgreSQL
# Use external database (Supabase, Neon, etc.) instead
# module "postgresql" {
#   source = "../../modules/postgresql"
#
#   project                  = var.project
#   environment              = var.environment
#   resource_group_name       = azurerm_resource_group.this.name
#   location                 = azurerm_resource_group.this.location
#   admin_username           = var.db_username
#   admin_password           = random_password.database_password.result
#   sku_name                 = var.db_sku_name
#   storage_mb               = var.db_storage_mb
#   postgres_version         = var.db_version
#   database_name            = var.db_name
#   subnet_id                = module.network.database_subnet_id
#   private_dns_zone_id      = module.network.private_dns_zone_id
#   backup_retention_days    = 7
#   geo_redundant_backup_enabled = false
#   high_availability_mode   = "SameZone"
# }

module "acr" {
  source = "../../modules/acr"

  project             = var.project
  environment         = var.environment
  resource_group_name  = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  sku                 = "Standard"
  admin_enabled       = true
}

resource "azurerm_role_assignment" "acr_pull_frontend" {
  scope                = module.acr.id
  role_definition_name = "AcrPull"
  principal_id         = module.aca_frontend.identity_principal_id
}

resource "azurerm_role_assignment" "acr_pull_backend" {
  scope                = module.acr.id
  role_definition_name = "AcrPull"
  principal_id         = module.aca_backend.identity_principal_id
}

module "aca_environment" {
  source = "../../modules/aca-environment"

  project                   = var.project
  environment               = var.environment
  resource_group_name        = azurerm_resource_group.this.name
  location                  = azurerm_resource_group.this.location
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id
}

module "aca_frontend" {
  source = "../../modules/aca-frontend"

  project                     = var.project
  environment                 = var.environment
  resource_group_name          = azurerm_resource_group.this.name
  location                    = azurerm_resource_group.this.location
  container_app_environment_id = module.aca_environment.id
  acr_login_server             = module.acr.login_server
  image_name                   = "${var.project}-frontend"
  image_tag                    = var.image_tag
  container_port               = 3000
  cpu                          = var.frontend_cpu
  memory                       = var.frontend_memory
  min_replicas                 = var.frontend_min_replicas
  max_replicas                 = var.frontend_max_replicas
  ingress_external             = true
  api_url                      = "https://${module.aca_backend.latest_revision_fqdn}"
  node_env                     = "production"
  custom_domain_name           = null
  certificate_id               = null
}

module "aca_backend" {
  source = "../../modules/aca-backend"

  project                     = var.project
  environment                 = var.environment
  resource_group_name          = azurerm_resource_group.this.name
  location                    = azurerm_resource_group.this.location
  container_app_environment_id = module.aca_environment.id
  acr_login_server             = module.acr.login_server
  image_name                   = "${var.project}-backend"
  image_tag                    = var.image_tag
  container_port               = 8000
  cpu                          = var.backend_cpu
  memory                       = var.backend_memory
  min_replicas                 = var.backend_min_replicas
  max_replicas                 = var.backend_max_replicas
  ingress_external             = false
  cors_origins                 = var.cors_origins
  database_url                 = var.database_url != "" ? var.database_url : "postgresql://user:pass@localhost:5432/tododb"
  secrets                      = {}
}

