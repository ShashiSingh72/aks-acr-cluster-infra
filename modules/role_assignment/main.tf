terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}

resource "azurerm_role_assignment" "acr_pull" {
  for_each = var.acr_role_assignments

  scope                            = each.value.acr_id
  role_definition_name             = each.value.role_definition_name
  principal_id                     = each.value.principal_id
  skip_service_principal_aad_check = true
}
