module "resource_group" {
  source = "../../modules/resource_group"

  resource_groups = {
    for k, v in var.resource_groups : k => {
      name     = v.name
      location = v.location
      tags     = merge(var.common_tags, v.tags)
    }
  }
}

module "acr" {
  source = "../../modules/acr"

  acrs = {
    for k, v in var.acrs : k => {
      name                          = v.name
      resource_group_name           = module.resource_group.resource_groups[v.rg_key].name
      location                      = var.resource_groups[v.rg_key].location
      sku                           = v.sku
      admin_enabled                 = v.admin_enabled
      public_network_access_enabled = v.public_network_access_enabled
      tags                          = merge(var.common_tags, v.tags)
    }
  }
}

module "aks" {
  source = "../../modules/aks"

  aks_clusters = {
    for k, v in var.aks_clusters : k => {
      name                = v.name
      resource_group_name = module.resource_group.resource_groups[v.rg_key].name
      location            = var.resource_groups[v.rg_key].location
      dns_prefix          = v.dns_prefix
      kubernetes_version  = v.kubernetes_version
      sku_tier            = v.sku_tier
      network_plugin      = v.network_plugin
      default_node_pool   = v.default_node_pool
      tags                = merge(var.common_tags, v.tags)
    }
  }
}

module "role_assignment" {
  source = "../../modules/role_assignment"

  acr_role_assignments = {
    for k, v in var.acr_role_assignments : k => {
      acr_id               = module.acr.acrs[v.acr_key].id
      principal_id         = module.aks.aks_clusters[v.aks_key].kubelet_identity_object_id
      role_definition_name = v.role_definition_name
    }
  }
}
