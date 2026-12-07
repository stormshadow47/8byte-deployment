resource "azurerm_container_app_environment" "this" {
  name                = "${var.project}-${var.environment}-cae"
  location            = var.location
  resource_group_name = var.resource_group_name
  log_analytics_workspace_id = var.log_analytics_workspace_id

  tags = {
    Name        = "${var.project}-${var.environment}-cae"
    Environment = var.environment
    Project     = var.project
  }
}
