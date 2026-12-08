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
  role_definition_name             = "Storage Account Contributor"
  principal_id                     = azurerm_user_assigned_identity.bootstrap_identity.principal_id
  skip_service_principal_aad_check = true
}


resource "azurerm_role_assignment" "bootstrap_acr_reader" {
  scope                            = module.acr.acr_container_id
  role_definition_name             = "Reader"
  principal_id                     = azurerm_user_assigned_identity.bootstrap_identity.principal_id
  skip_service_principal_aad_check = true
}

data "azurerm_subscription" "current" {}


resource "azurerm_role_definition" "rg_creator" {
  name        = "Resource-Group-Creator-Only"
  scope       = data.azurerm_subscription.current.id
  description = "Allows creating and reading resource groups without subscription-wide Contributor access"

  permissions {
    actions = [
      "Microsoft.Resources/subscriptions/resourceGroups/read",
      "Microsoft.Resources/subscriptions/resourceGroups/write",
      "Microsoft.Resources/subscriptions/resourceGroups/delete",
    ]
    not_actions = []
  }

  assignable_scopes = [
    data.azurerm_subscription.current.id
  ]
}


resource "azurerm_role_assignment" "bootstrap_rg_creator" {
  scope                            = data.azurerm_subscription.current.id
  role_definition_id               = azurerm_role_definition.rg_creator.role_definition_resource_id
  principal_id                     = azurerm_user_assigned_identity.bootstrap_identity.principal_id
  skip_service_principal_aad_check = true
}


resource "azurerm_role_assignment" "bootstrap_infra_contributor" {
  scope                            = azurerm_resource_group.resource_group.id
  role_definition_name             = "Contributor"
  principal_id                     = azurerm_user_assigned_identity.bootstrap_identity.principal_id
  skip_service_principal_aad_check = true
}


resource "azurerm_role_definition" "pipeline_custom_role" {
  name  = "Custom Role for CI/CD Pipeline"
  scope = data.azurerm_subscription.current.id


  permissions {
    actions = [
      "Microsoft.Resources/subscriptions/resourceGroups/*",
      "Microsoft.Network/*",
      "Microsoft.ManagedIdentity/*",
      "Microsoft.ContainerService/*",
      "Microsoft.ContainerRegistry/*",
      "Microsoft.Storage/*",
      "Microsoft.Authorization/roleAssignments/read",
      "Microsoft.Authorization/roleAssignments/write",
      "Microsoft.Authorization/roleAssignments/delete",
    ]
    not_actions = []
  }

  assignable_scopes = [
    data.azurerm_subscription.current.id
  ]
}


resource "azurerm_role_assignment" "pipeline_custom_role_assignment" {
  scope              = data.azurerm_subscription.current.id
  role_definition_id = azurerm_role_definition.pipeline_custom_role.role_definition_resource_id
  principal_id       = azurerm_user_assigned_identity.bootstrap_identity.principal_id

  skip_service_principal_aad_check = true
}



module "acr" {
  source                        = "./modules/acr"
  resource_group_infra_location = azurerm_resource_group.resource_group.location
  resource_group_infra_name     = azurerm_resource_group.resource_group.name

}

resource "azurerm_user_assigned_identity" "user_identity" {
  name                = "user-identity"
  resource_group_name = azurerm_resource_group.resource_group.name
  location            = azurerm_resource_group.resource_group.location
}


