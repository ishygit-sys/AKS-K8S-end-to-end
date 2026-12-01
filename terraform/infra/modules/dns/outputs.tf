output "dns_zone_name" {
  value = azurerm_dns_zone.dns_zone.name

}

output "dns_zone_resource_group" {
  value = azurerm_dns_zone.dns_zone.resource_group_name

}

output "dns_identity_client_id" {
  value = azurerm_user_assigned_identity.dns_identity.client_id

}


output "name_servers" {
  value = azurerm_dns_zone.dns_zone.name_servers

}
