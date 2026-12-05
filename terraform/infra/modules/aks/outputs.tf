output "Kubelet_object_id" {
  value = azurerm_kubernetes_cluster.aks_k8s_cluster.kubelet_identity[0].object_id

}

