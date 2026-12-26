variable "subscription_id" {
  description = "Azure subscription ID. Leave null to use the ARM_SUBSCRIPTION_ID environment variable or active Azure CLI context."
  type        = string
  default     = null
}

variable "common_tags" {
  description = "Default tags merged into all created resources."
  type        = map(string)
  default     = {}
}

variable "resource_groups" {
  description = "Map of Azure Resource Groups to create. Keys are referenced by ACR and AKS definitions."
  type = map(object({
    name     = string
    location = string
    tags     = optional(map(string), {})
  }))
}

variable "acrs" {
  description = "Map of Azure Container Registries to create. Each entry references a key in var.resource_groups."
  type = map(object({
    name                          = string
    rg_key                        = string
    sku                           = optional(string, "Basic")
    admin_enabled                 = optional(bool, false)
    public_network_access_enabled = optional(bool, true)
    tags                          = optional(map(string), {})
  }))
}

variable "aks_clusters" {
  description = "Map of AKS clusters to create. Each entry references a key in var.resource_groups."
  type = map(object({
    name               = string
    rg_key             = string
    dns_prefix         = string
    kubernetes_version = optional(string)
    sku_tier           = optional(string, "Free")
    network_plugin     = optional(string, "azure")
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
}

variable "acr_role_assignments" {
  description = "Map of ACR-to-AKS RBAC role assignments. Each entry references keys in var.acrs and var.aks_clusters."
  type = map(object({
    acr_key              = string
    aks_key              = string
    role_definition_name = optional(string, "AcrPull")
  }))
}
