output "aks_clusters" {
  description = "Map of created AKS clusters with their key attributes."
  value = {
    for k, cluster in azurerm_kubernetes_cluster.this : k => {
      id                         = cluster.id
      name                       = cluster.name
      resource_group_name        = cluster.resource_group_name
      location                   = cluster.location
      fqdn                       = cluster.fqdn
      kubernetes_version         = cluster.kubernetes_version
      control_plane_principal_id = cluster.identity[0].principal_id
      kubelet_identity_object_id = cluster.kubelet_identity[0].object_id
      kubelet_identity_client_id = cluster.kubelet_identity[0].client_id
    }
  }
}

output "latest_kubernetes_versions" {
  description = "Latest non-preview Kubernetes versions resolved by location."
  value = {
    for loc, versions in data.azurerm_kubernetes_service_versions.this : loc => versions.latest_version
  }
}
