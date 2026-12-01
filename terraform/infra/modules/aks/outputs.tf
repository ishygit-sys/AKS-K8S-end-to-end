output "kubelet_object_id" {
  value = azurerm_kubernetes_cluster.aks-k8s-cluster.kubelet_identity[0].object_id

}

