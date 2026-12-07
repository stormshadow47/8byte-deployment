resource "azurerm_container_registry" "this" {
  name                = "${var.project}${var.environment}acr"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = var.sku
  admin_enabled       = var.admin_enabled

  tags = {
    Name        = "${var.project}-${var.environment}-acr"
    Environment = var.environment
    Project     = var.project
  }
}
