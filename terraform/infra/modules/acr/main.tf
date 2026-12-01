resource "azurerm_container_registry" "acr" {
  name                = "containerregistry1"
  resource_group_name = var.resource_group_infra_name
  location            = var.resource_group_infra_location
  sku                 = "Basic"
  admin_enabled       = false
}

resource "azurerm_role_assignment" "role_assignment" {
  scope                            = azurerm_container_registry.acr.id
  role_definition_name             = "AcrPull"
  principal_id                     = var.Kubelet_object_id
  skip_service_principal_aad_check = true

}
