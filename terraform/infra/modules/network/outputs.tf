output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = azurerm_subnet.public_subnet.id
}

output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = azurerm_subnet.private_subnet.id
  depends_on  = [azurerm_subnet_nat_gateway_association.nat_gateway_association]
}



output "nat_gateway_id" {
  value = azurerm_nat_gateway.nat_gateway.id

}
