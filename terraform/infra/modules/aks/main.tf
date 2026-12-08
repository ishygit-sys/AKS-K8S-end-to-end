resource "azurerm_role_assignment" "aks_network_contributor" {
  scope                = var.private_subnet_id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_user_assigned_identity.user_identity.principal_id
}




resource "azurerm_user_assigned_identity" "user_identity" {
  location            = var.resource_group_infra_location
  name                = "user-identity"
  resource_group_name = var.resource_group_infra_name
}

resource "azurerm_role_assignment" "kubelet_role" {
  scope                = azurerm_user_assigned_identity.user_identity.id
  role_definition_name = "Managed Identity Operator"
  principal_id         = azurerm_user_assigned_identity.user_identity.principal_id

}


resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = var.acr_id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_user_assigned_identity.user_identity.principal_id
}




resource "azurerm_kubernetes_cluster" "aks_k8s_cluster" {
  name                = "aks-k8s-cluster"
  location            = var.resource_group_infra_location
  resource_group_name = var.resource_group_infra_name
  dns_prefix          = "faved-aks-nm"


  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.user_identity.id]

  }

  default_node_pool {
    name                        = "default"
    vm_size                     = "Standard_D2s_v6"
    node_count                  = 2
    vnet_subnet_id              = var.private_subnet_id
    temporary_name_for_rotation = "defaulttemp"

  }

  kubelet_identity {
    user_assigned_identity_id = azurerm_user_assigned_identity.user_identity.id
    client_id                 = azurerm_user_assigned_identity.user_identity.client_id
    object_id                 = azurerm_user_assigned_identity.user_identity.principal_id
  }

  network_profile {
    network_plugin    = "azure"
    load_balancer_sku = "standard"
    outbound_type     = "userAssignedNATGateway"

    service_cidr   = "10.96.0.0/12"
    dns_service_ip = "10.96.0.10"
  }

  node_provisioning_profile {
    mode = "Manual"
  }

  oidc_issuer_enabled       = true
  workload_identity_enabled = true

  depends_on = [
    azurerm_role_assignment.aks_network_contributor,
    azurerm_role_assignment.kubelet_role

  ]
}


resource "azurerm_federated_identity_credential" "eso_federated" {
  name                      = "eso-federated-credential"
  user_assigned_identity_id = azurerm_user_assigned_identity.user_identity.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = azurerm_kubernetes_cluster.aks_k8s_cluster.oidc_issuer_url
  subject                   = "system:serviceaccount:external-secrets:external-secrets"
}


resource "azurerm_role_assignment" "aks_kv_secrets_user" {
  scope                = var.key_vault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.user_identity.principal_id
}
