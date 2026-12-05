resource "azurerm_container_registry" "acr" {
  name                = "acrfavednm2026"
  resource_group_name = var.resource_group_infra_name
  location            = var.resource_group_infra_location
  sku                 = "Basic"
  admin_enabled       = false
}

