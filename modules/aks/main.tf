terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}

resource "azurerm_kubernetes_cluster" "this" {
  for_each = var.aks_clusters

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  dns_prefix          = each.value.dns_prefix
  kubernetes_version  = coalesce(each.value.kubernetes_version, data.azurerm_kubernetes_service_versions.this[each.value.location].latest_version)
  sku_tier            = each.value.sku_tier

  default_node_pool {
    name                 = each.value.default_node_pool.name
    node_count           = each.value.default_node_pool.auto_scaling_enabled ? null : each.value.default_node_pool.node_count
    vm_size              = each.value.default_node_pool.vm_size
    auto_scaling_enabled = each.value.default_node_pool.auto_scaling_enabled
    min_count            = each.value.default_node_pool.auto_scaling_enabled ? each.value.default_node_pool.min_count : null
    max_count            = each.value.default_node_pool.auto_scaling_enabled ? each.value.default_node_pool.max_count : null
    os_disk_size_gb      = each.value.default_node_pool.os_disk_size_gb
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin    = each.value.network_plugin
    load_balancer_sku = "standard"
  }

  tags = each.value.tags
}
