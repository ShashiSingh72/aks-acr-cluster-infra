output "acrs" {
  description = "Map of created Azure Container Registries with their key attributes."
  value = {
    for k, acr in azurerm_container_registry.this : k => {
      id                  = acr.id
      name                = acr.name
      login_server        = acr.login_server
      resource_group_name = acr.resource_group_name
      location            = acr.location
      sku                 = acr.sku
    }
  }
}
