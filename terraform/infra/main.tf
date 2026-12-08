resource "azurerm_resource_group" "resource_group_infra" {
  name     = "rg-tfstate-infra"
  location = "uksouth"

}


module "network" {
  source                        = "./modules/network"
  resource_group_infra_location = azurerm_resource_group.resource_group_infra.location
  resource_group_infra_name     = azurerm_resource_group.resource_group_infra.name

}


data "azurerm_container_registry" "acr" {
  name                = "acrfavednm2026"
  resource_group_name = "rg-tfstate-nm"
}

data "azurerm_key_vault" "cloudflare_kv" {
  name                = "cloudflare"
  resource_group_name = "rg-tfstate-nm"
}

module "aks" {
  source                        = "./modules/aks"
  resource_group_infra_location = azurerm_resource_group.resource_group_infra.location
  resource_group_infra_name     = azurerm_resource_group.resource_group_infra.name
  private_subnet_id             = module.network.private_subnet_id
  nat_gateway_id                = module.network.nat_gateway_id
  acr_id                        = data.azurerm_container_registry.acr.id
  key_vault_id                  = data.azurerm_key_vault.cloudflare_kv.id
}

module "dns" {
  source                        = "./modules/dns"
  resource_group_infra_location = azurerm_resource_group.resource_group_infra.location
  resource_group_infra_name     = azurerm_resource_group.resource_group_infra.name

}
