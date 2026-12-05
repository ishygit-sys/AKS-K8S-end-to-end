resource "azurerm_container_registry" "acr" {
  name                = "acrfavednm2026"
  resource_group_name = var.resource_group_infra_name
  location            = var.resource_group_infra_location
  sku                 = "Basic"
  admin_enabled       = false
}

resource "azurerm_role_assignment" "role_assignment" {
  scope                            = azurerm_container_registry.acr.id
  role_definition_name             = "AcrPush"
  principal_id                     = var.ci-cd_identity_id
  skip_service_principal_aad_check = true

}
