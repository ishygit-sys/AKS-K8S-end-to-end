resource "azurerm_user_assigned_identity" "bootstrap_identity" {
  location            = azurerm_resource_group.resource_group.location
  name                = "bootstrap-identity"
  resource_group_name = azurerm_resource_group.resource_group.name
}


resource "azurerm_federated_identity_credential" "bootstrap_identity_credential" {
  name                      = "bootstrap_identity_credential"
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  user_assigned_identity_id = azurerm_user_assigned_identity.bootstrap_identity.id
  subject                   = "repo:ishygit-sys@336461664/AKS-K8S-end-to-end@1472275162:ref:refs/heads/main"
}


resource "azurerm_role_assignment" "bootstrap_role_assignment" {
  scope                            = module.acr.acr_container_id
  role_definition_name             = "AcrPush"
  principal_id                     = azurerm_user_assigned_identity.bootstrap_identity.principal_id
  skip_service_principal_aad_check = true
}

resource "azurerm_role_assignment" "Storage_read_role" {
  scope                            = azurerm_storage_account.storage_account.id
  role_definition_name             = "Storage Blob Data Contributor"
  principal_id                     = azurerm_user_assigned_identity.bootstrap_identity.principal_id
  skip_service_principal_aad_check = true
}


resource "azurerm_role_assignment" "storage_account_reader" {
  scope                            = azurerm_storage_account.storage_account.id
  role_definition_name             = "Reader"
  principal_id                     = azurerm_user_assigned_identity.bootstrap_identity.principal_id
  skip_service_principal_aad_check = true
}

module "acr" {
  source                        = "./modules/acr"
  resource_group_infra_location = azurerm_resource_group.resource_group.location
  resource_group_infra_name     = azurerm_resource_group.resource_group.name

}

