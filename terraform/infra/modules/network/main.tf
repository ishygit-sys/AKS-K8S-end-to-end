resource "azurerm_virtual_network" "virtual_network" {
  name                = "virtual-network"
  location            = var.resource_group_infra_location
  resource_group_name = var.resource_group_infra_name
  address_space       = ["10.0.0.0/16"]

}


resource "azurerm_subnet" "private_subnet" {
  name                            = "private-subnet"
  resource_group_name             = var.resource_group_infra_name
  virtual_network_name            = azurerm_virtual_network.virtual_network.name
  address_prefixes                = ["10.0.2.0/24"]
  default_outbound_access_enabled = false



}

resource "azurerm_subnet" "public_subnet" {
  name                 = "public-subnet"
  resource_group_name  = var.resource_group_infra_name
  virtual_network_name = azurerm_virtual_network.virtual_network.name
  address_prefixes     = ["10.0.1.0/24"]



}

resource "azurerm_public_ip" "public_ip" {
  name                = "acceptanceTestPublicIp1"
  resource_group_name = var.resource_group_infra_name
  location            = var.resource_group_infra_location
  allocation_method   = "Static"
  sku                 = "Standard"

}




resource "azurerm_nat_gateway" "nat_gateway" {
  name                = "nat-gateway"
  location            = var.resource_group_infra_location
  resource_group_name = var.resource_group_infra_name
  sku_name            = "Standard"

}


resource "azurerm_subnet_nat_gateway_association" "nat_gateway_association" {
  subnet_id      = azurerm_subnet.private_subnet.id
  nat_gateway_id = azurerm_nat_gateway.nat_gateway.id
}

resource "azurerm_nat_gateway_public_ip_association" "nat_gateway_public_ip" {
  nat_gateway_id       = azurerm_nat_gateway.nat_gateway.id
  public_ip_address_id = azurerm_public_ip.public_ip.id
}




resource "azurerm_network_security_group" "security_group" {
  name                = "security_group"
  location            = var.resource_group_infra_location
  resource_group_name = var.resource_group_infra_name

  security_rule {
    name                       = "AllowHTTPAndHTTPS"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_ranges    = ["80", "443"]
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

}


resource "azurerm_subnet_network_security_group_association" "security_group_associatio" {
  subnet_id                 = azurerm_subnet.private_subnet.id
  network_security_group_id = azurerm_network_security_group.security_group.id
}


