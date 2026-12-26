variable "acr_role_assignments" {
  description = "Map of role assignments granting AKS kubelet identity permissions on ACR."
  type = map(object({
    acr_id               = string
    principal_id         = string
    role_definition_name = optional(string, "AcrPull")
  }))
}
