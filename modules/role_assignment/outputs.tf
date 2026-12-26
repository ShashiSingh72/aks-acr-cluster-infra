output "role_assignments" {
  description = "Map of created ACR role assignments for AKS kubelet identities."
  value = {
    for k, ra in azurerm_role_assignment.acr_pull : k => {
      id                   = ra.id
      scope                = ra.scope
      role_definition_name = ra.role_definition_name
      principal_id         = ra.principal_id
    }
  }
}
