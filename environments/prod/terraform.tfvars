# Optional: set explicitly or export ARM_SUBSCRIPTION_ID / use `az account set`
# subscription_id = "00000000-0000-0000-0000-000000000000"

common_tags = {
  environment = "prod"
  managed_by  = "terraform"
}

resource_groups = {
  prod = {
    name     = "rg-aks-acr-prod-cin"
    location = "centralindia"
    tags = {
      component = "platform"
    }
  }
}

acrs = {
  prod = {
    # ACR names must be globally unique and 5-50 alphanumeric characters only.
    name          = "acraksprodunique001"
    rg_key        = "prod"
    sku           = "Premium"
    admin_enabled = false
  }
}

aks_clusters = {
  prod = {
    name       = "aks-prod-cin-001"
    rg_key     = "prod"
    dns_prefix = "aks-prod-cin-001"
    # Leave kubernetes_version unset to use the latest non-preview version via data source.
    sku_tier       = "Standard"
    network_plugin = "azure"
    default_node_pool = {
      name                 = "system"
      vm_size              = "Standard_D2s_v4"
      auto_scaling_enabled = true
      min_count            = 1
      max_count            = 2
      os_disk_size_gb      = 64
    }
  }
}

acr_role_assignments = {
  prod_acr_pull = {
    acr_key              = "prod"
    aks_key              = "prod"
    role_definition_name = "AcrPull"
  }
}
