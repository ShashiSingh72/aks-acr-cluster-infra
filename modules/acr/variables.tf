variable "acrs" {
  description = "Map of Azure Container Registries to create."
  type = map(object({
    name                          = string
    resource_group_name           = string
    location                      = string
    sku                           = optional(string, "Basic")
    admin_enabled                 = optional(bool, false)
    public_network_access_enabled = optional(bool, true)
    tags                          = optional(map(string), {})
  }))

  validation {
    condition     = alltrue([for k, v in var.acrs : can(regex("^[a-zA-Z0-9]{5,50}$", v.name))])
    error_message = "Each ACR name must be 5-50 alphanumeric characters only (no hyphens or special characters)."
  }

  validation {
    condition     = alltrue([for k, v in var.acrs : contains(["Basic", "Standard", "Premium"], v.sku)])
    error_message = "Each ACR sku must be one of: Basic, Standard, Premium."
  }
}
