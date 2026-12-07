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

resource "azurerm_role_assignment" "acr_pull" {
  scope                = var.acr_id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_user_assigned_identity.this.principal_id
}

resource "azurerm_container_app" "this" {
  name                         = "${var.project}-${var.environment}-frontend"
  resource_group_name          = var.resource_group_name
  container_app_environment_id = var.container_app_environment_id
  revision_mode                = "Single"

  depends_on = [azurerm_role_assignment.acr_pull]

  identity {
    type = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.this.id]
  }

  registry {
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
        name  = "BACKEND_URL"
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
