# Optional: set explicitly or export ARM_SUBSCRIPTION_ID / use `az account set`
subscription_id = "01ea0417-d11f-43fb-abdd-b2f167d94a39"

common_tags = {
  environment = "dev"
  managed_by  = "terraform"
}

resource_groups = {
  dev = {
    name     = "rg-aks-acr-dev-eus"
    location = "eastus"
    tags = {
      component = "platform"
    }
  }
}

acrs = {
  dev = {
    # ACR names must be globally unique and 5-50 alphanumeric characters only.
    name          = "acraksdevunique001"
    rg_key        = "dev"
    sku           = "Basic"
    admin_enabled = false
  }
}

aks_clusters = {
  dev = {
    name       = "aks-dev-eus-001"
    rg_key     = "dev"
    dns_prefix = "aks-dev-eus-001"
    # Leave kubernetes_version unset to use the latest non-preview version via data source.
    sku_tier       = "Free"
    network_plugin = "azure"
    default_node_pool = {
      name                 = "system"
      vm_size              = "Standard_D2s_v3"
      node_count           = 1
      auto_scaling_enabled = false
      os_disk_size_gb      = 30
    }
  }
}

acr_role_assignments = {
  dev_acr_pull = {
    acr_key              = "dev"
    aks_key              = "dev"
    role_definition_name = "AcrPull"
  }
}
