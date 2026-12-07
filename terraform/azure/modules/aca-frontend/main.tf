resource "azurerm_user_assigned_identity" "this" {
  name                = "${var.project}-${var.environment}-frontend-identity"
  resource_group_name = var.resource_group_name
  location            = var.location

  tags = {
    Name        = "${var.project}-${var.environment}-frontend-identity"
    Environment = var.environment
    Project     = var.project
  }
}

resource "azurerm_container_app" "this" {
  name                         = "${var.project}-${var.environment}-frontend"
  resource_group_name          = var.resource_group_name
  container_app_environment_id = var.container_app_environment_id
  revision_mode                = "Single"

  identity {
    type = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.this.id]
  }

  registry_credential {
    server   = var.acr_login_server
    identity = azurerm_user_assigned_identity.this.id
  }

  ingress {
    external_enabled = var.ingress_external
    target_port     = var.container_port
    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }

  template {
    container {
      name  = "frontend"
      image = "${var.acr_login_server}/${var.image_name}:${var.image_tag}"
      cpu    = var.cpu
      memory = var.memory

      env {
        name  = "NEXT_PUBLIC_API_URL"
        value = var.api_url
      }
      env {
        name  = "NODE_ENV"
        value = var.node_env
      }
    }

    min_replicas = var.min_replicas
    max_replicas = var.max_replicas
  }

  tags = {
    Name        = "${var.project}-${var.environment}-frontend"
    Environment = var.environment
    Project     = var.project
  }
}
