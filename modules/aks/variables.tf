variable "aks_clusters" {
  description = "Map of Azure Kubernetes Service (AKS) clusters to create."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    dns_prefix          = string
    kubernetes_version  = optional(string)
    sku_tier            = optional(string, "Free")
    network_plugin      = optional(string, "azure")
    default_node_pool = object({
      name                 = optional(string, "system")
      vm_size              = optional(string, "Standard_D2s_v3")
      node_count           = optional(number, 1)
      auto_scaling_enabled = optional(bool, false)
      min_count            = optional(number)
      max_count            = optional(number)
      os_disk_size_gb      = optional(number, 30)
    })
    tags = optional(map(string), {})
  }))

  validation {
    condition     = alltrue([for k, v in var.aks_clusters : contains(["Free", "Standard", "Premium"], v.sku_tier)])
    error_message = "Each AKS cluster sku_tier must be one of: Free, Standard, Premium."
  }

  validation {
    condition     = alltrue([for k, v in var.aks_clusters : contains(["azure", "kubenet", "none"], v.network_plugin)])
    error_message = "Each AKS cluster network_plugin must be one of: azure, kubenet, none."
  }

  validation {
    condition = alltrue([
      for k, v in var.aks_clusters : (
        v.default_node_pool.auto_scaling_enabled
        ? (v.default_node_pool.min_count != null && v.default_node_pool.max_count != null)
        : (v.default_node_pool.node_count != null)
      )
    ])
    error_message = "When auto_scaling_enabled is true, both min_count and max_count must be set; otherwise node_count must be set."
  }
}
