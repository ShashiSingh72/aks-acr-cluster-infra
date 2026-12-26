# Optional: set explicitly or export ARM_SUBSCRIPTION_ID / use `az account set`
# subscription_id = "00000000-0000-0000-0000-000000000000"

common_tags = {
  environment = "qa"
  managed_by  = "terraform"
}

resource_groups = {
  qa = {
    name     = "rg-aks-acr-qa-cin"
    location = "centralindia"
    tags = {
      component = "platform"
    }
  }
}

acrs = {
  qa = {
    # ACR names must be globally unique and 5-50 alphanumeric characters only.
    name          = "acraksqaunique001"
    rg_key        = "qa"
    sku           = "Standard"
    admin_enabled = false
  }
}

aks_clusters = {
  qa = {
    name       = "aks-qa-cin-001"
    rg_key     = "qa"
    dns_prefix = "aks-qa-cin-001"
    # Leave kubernetes_version unset to use the latest non-preview version via data source.
    sku_tier       = "Free"
    network_plugin = "azure"
    default_node_pool = {
      name                 = "system"
      vm_size              = "Standard_D2s_v4"
      auto_scaling_enabled = true
      min_count            = 1
      max_count            = 2
      os_disk_size_gb      = 30
    }
  }
}

acr_role_assignments = {
  qa_acr_pull = {
    acr_key              = "qa"
    aks_key              = "qa"
    role_definition_name = "AcrPull"
  }
}
