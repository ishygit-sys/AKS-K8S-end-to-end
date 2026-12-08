output "Kubelet_object_id" {
  value = azurerm_kubernetes_cluster.aks_k8s_cluster.kubelet_identity[0].object_id

}

output "user_identity_client_id" {
  value = data.azurerm_user_assigned_identity.user_identity.client_id
}
