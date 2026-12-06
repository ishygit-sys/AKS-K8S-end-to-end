resource "azurerm_dns_zone" "dns_zone" {
  name                = "dm.ishaaqia.co.uk"
  resource_group_name = var.resource_group_infra_name
}



resource "azurerm_user_assigned_identity" "dns_identity" {
  location            = var.resource_group_infra_location
  name                = "dns-identity"
  resource_group_name = var.resource_group_infra_name
}

resource "azurerm_role_assignment" "dns_zone_contributor" {
  scope                = azurerm_dns_zone.dns_zone.id
  role_definition_name = "DNS Zone Contributor"
  principal_id         = azurerm_user_assigned_identity.dns_identity.principal_id

  depends_on = [
    azurerm_dns_zone.dns_zone,
    azurerm_user_assigned_identity.dns_identity
  ]
}


