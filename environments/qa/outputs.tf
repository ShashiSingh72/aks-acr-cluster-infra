output "azure_context" {
  description = "Current Azure tenant and subscription details from data sources."
  value = {
    tenant_id         = data.azurerm_client_config.current.tenant_id
    subscription_id   = data.azurerm_subscription.current.subscription_id
    subscription_name = data.azurerm_subscription.current.display_name
  }
}

output "resource_groups" {
  description = "Created resource groups."
  value       = module.resource_group.resource_groups
}

output "acrs" {
  description = "Created Azure Container Registries."
  value       = module.acr.acrs
}

output "aks_clusters" {
  description = "Created AKS clusters."
  value       = module.aks.aks_clusters
}

output "latest_kubernetes_versions" {
  description = "Latest non-preview Kubernetes versions resolved per AKS location."
  value       = module.aks.latest_kubernetes_versions
}

output "acr_role_assignments" {
  description = "RBAC role assignments granting AKS kubelet identities access to ACR."
  value       = module.role_assignment.role_assignments
}
