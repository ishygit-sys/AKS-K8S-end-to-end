resource "azurerm_resource_group" "resource_group_infra" {
  name     = "rg-tfstate-infra"
  location = "northeurope"

}


module "network" {
  source                        = "./modules/network"
  resource_group_infra_location = azurerm_resource_group.resource_group_infra.location
  resource_group_infra_name     = azurerm_resource_group.resource_group_infra.name

}


module "aks" {
  source                        = "./modules/aks"
  resource_group_infra_location = azurerm_resource_group.resource_group_infra.location
  resource_group_infra_name     = azurerm_resource_group.resource_group_infra.name
  private_subnet_id             = module.network.private_subnet_id
  nat_gateway_id                = module.network.nat_gateway_id

}


module "acr" {
  source                        = "./modules/acr"
  resource_group_infra_location = azurerm_resource_group.resource_group_infra.location
  resource_group_infra_name     = azurerm_resource_group.resource_group_infra.name
  Kubelet_object_id             = module.aks.kubelet_object_id

}


module "dns" {
  source                        = "./modules/dns"
  resource_group_infra_location = azurerm_resource_group.resource_group_infra.location
  resource_group_infra_name     = azurerm_resource_group.resource_group_infra.name

}
