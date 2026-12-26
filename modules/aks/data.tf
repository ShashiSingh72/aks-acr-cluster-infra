data "azurerm_kubernetes_service_versions" "this" {
  for_each = toset([for v in var.aks_clusters : v.location])

  location        = each.value
  include_preview = false
}
