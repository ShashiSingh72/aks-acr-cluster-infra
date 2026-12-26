output "resource_groups" {
  description = "Map of created resource groups with their key attributes."
  value = {
    for k, rg in azurerm_resource_group.this : k => {
      id       = rg.id
      name     = rg.name
      location = rg.location
      tags     = rg.tags
    }
  }
}
