# AKS & ACR Cluster Infrastructure (Terraform)

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D%201.5.0-7B42BC?logo=terraform&logoColor=white)
![AzureRM](https://img.shields.io/badge/AzureRM-~%3E%204.0-0078D4?logo=microsoftazure&logoColor=white)
![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)

A modular, multi-environment Terraform codebase for provisioning **Azure Kubernetes Service (AKS)** clusters, **Azure Container Registries (ACR)**, **Resource Groups**, and passwordless **RBAC (`AcrPull`)** integration on Microsoft Azure.

Designed with clean module boundaries, strict input validations, environment isolation (`dev`, `qa`, `prod`), and production-ready defaults so you can deploy, scale, or adapt the stack quickly.

---

## Architecture

```mermaid
flowchart LR
    subgraph Env["Environment Root (dev / qa / prod)"]
        TFVARS["terraform.tfvars"]
        DATA["Azure Context\n(client_config / subscription)"]
    end

    subgraph Modules["Reusable Terraform Modules"]
        RG["modules/resource_group"]
        ACR["modules/acr"]
        AKS["modules/aks"]
        RBAC["modules/role_assignment"]
    end

    subgraph Azure["Microsoft Azure"]
        AZ_RG["Resource Group"]
        AZ_ACR["Container Registry\n(Admin Disabled)"]
        AZ_AKS["AKS Cluster\n(SystemAssigned Identity\n+ Azure CNI)"]
        AZ_VER["Latest Non-Preview\nK8s Version Lookup"]
        AZ_RA["Role Assignment\n(AcrPull)"]
    end

    TFVARS --> RG & ACR & AKS & RBAC
    RG --> AZ_RG
    ACR --> AZ_ACR
    AKS --> AZ_AKS
    AZ_VER -.-> AKS
    AZ_ACR --> RBAC
    AZ_AKS -- "kubelet_identity\nobject_id" --> RBAC
    RBAC --> AZ_RA
    AZ_AKS -. "Pulls images\nwithout passwords" .-> AZ_ACR
```

### Key Highlights

- **Multi-Environment Isolation:** Separate root configurations for `dev`, `qa`, and `prod`, each maintaining its own provider setup, variables, outputs, and state.
- **Map-Driven `for_each` Modules:** Every module accepts a map of objects, allowing you to add multiple resource groups, registries, clusters, or role assignments purely through `terraform.tfvars` without duplicating module blocks.
- **Secure-by-Default Registry Access:** ACR admin credentials are disabled (`admin_enabled = false`). AKS uses a `SystemAssigned` managed identity, and its **kubelet identity** receives scoped `AcrPull` access on the ACR via Azure RBAC.
- **Automatic Kubernetes Version Resolution:** When `kubernetes_version` is omitted, the `aks` module dynamically queries `azurerm_kubernetes_service_versions` (`include_preview = false`) to deploy the latest GA version in the target region.
- **Built-in Input Validations:** Validates non-empty resource group fields, ACR naming rules (5–50 alphanumeric characters), allowed SKUs, AKS network plugins (`azure`, `kubenet`, `none`), and autoscaling bounds (`min_count` / `max_count` vs. fixed `node_count`).
- **Consistent Tagging:** Merges `common_tags` with per-resource `tags` across Resource Groups, ACRs, and AKS clusters.
- **Ready for Remote State:** Includes commented `azurerm` backend blocks in each environment's `providers.tf` for isolated remote state storage.

---

## Repository Structure

```text
aks-acr-cluster-infra/
├── environments/
│   ├── dev/                 # Development environment configuration
│   │   ├── .terraform.lock.hcl
│   │   ├── data.tf          # Current tenant & subscription context
│   │   ├── main.tf          # Module wiring & tag merging
│   │   ├── outputs.tf
│   │   ├── providers.tf     # Terraform/AzureRM versions & optional backend
│   │   ├── terraform.tfvars
│   │   └── variables.tf
│   ├── qa/                  # QA environment configuration
│   └── prod/                # Production environment configuration
├── modules/
│   ├── resource_group/      # Azure Resource Group module
│   ├── acr/                 # Azure Container Registry module
│   ├── aks/                 # Azure Kubernetes Service module
│   └── role_assignment/     # ACR RBAC role assignment module
├── .gitignore
├── LICENSE
└── README.md
```

---

## Environment Comparison

| Setting | `dev` | `qa` | `prod` |
| --- | --- | --- | --- |
| **Resource Group** | `rg-aks-acr-dev-eus` | `rg-aks-acr-qa-eus` | `rg-aks-acr-prod-eus` |
| **Location** | `eastus` | `eastus` | `eastus` |
| **ACR Name** | `acraksdevunique001` | `acraksqaunique001` | `acraksprodunique001` |
| **ACR SKU** | `Basic` | `Standard` | `Premium` |
| **ACR Admin Enabled** | `false` | `false` | `false` |
| **AKS Cluster Name** | `aks-dev-eus-001` | `aks-qa-eus-001` | `aks-prod-eus-001` |
| **AKS SKU Tier** | `Free` | `Free` | `Standard` |
| **Network Plugin** | `azure` (Azure CNI) | `azure` (Azure CNI) | `azure` (Azure CNI) |
| **Load Balancer SKU** | `standard` | `standard` | `standard` |
| **System Pool VM Size** | `Standard_D2s_v3` | `Standard_D2s_v3` | `Standard_D4s_v3` |
| **Scaling Mode** | Fixed (`1` node) | Fixed (`2` nodes) | Autoscaling (`2`–`5` nodes) |
| **OS Disk Size** | `30` GB | `30` GB | `64` GB |
| **ACR RBAC Role** | `AcrPull` | `AcrPull` | `AcrPull` |

> **Note:** ACR names must be globally unique across Azure. Update `acrs.<env>.name` in `environments/<env>/terraform.tfvars` if a name is already taken.

---

## Modules Reference

| Module | Azure Resource / Data Source | Key Validations & Behavior | Primary Outputs |
| --- | --- | --- | --- |
| [`modules/resource_group`](modules/resource_group) | `azurerm_resource_group` | Non-empty `name` and `location`. | `resource_groups` (`id`, `name`, `location`, `tags`) |
| [`modules/acr`](modules/acr) | `azurerm_container_registry` | Alphanumeric name (5–50 chars); SKU in `Basic`, `Standard`, `Premium`; admin disabled by default. | `acrs` (`id`, `name`, `login_server`, `resource_group_name`, `location`, `sku`) |
| [`modules/aks`](modules/aks) | `azurerm_kubernetes_cluster`, `azurerm_kubernetes_service_versions` | Valid `sku_tier` & `network_plugin`; enforces `min_count`/`max_count` when autoscaling is enabled or `node_count` when disabled; auto-resolves latest GA K8s version. | `aks_clusters` (incl. `fqdn`, `control_plane_principal_id`, `kubelet_identity_object_id`, `kubelet_identity_client_id`), `latest_kubernetes_versions` |
| [`modules/role_assignment`](modules/role_assignment) | `azurerm_role_assignment` | Defaults to `AcrPull`; sets `skip_service_principal_aad_check = true` for reliable provisioning of newly created kubelet identities. | `role_assignments` (`id`, `scope`, `role_definition_name`, `principal_id`) |

---

## Prerequisites

- **Terraform** `>= 1.5.0`
- **Azure CLI** (`az`) authenticated to your target subscription
- Permissions to create Resource Groups, ACRs, AKS clusters, and RBAC Role Assignments (e.g., `Owner` or `Contributor` + `User Access Administrator`)
- (Optional) `kubectl` to interact with the deployed cluster

---

## Quick Start

1. **Clone the repository**

   ```bash
   git clone https://github.com/ShashiSingh72/aks-acr-cluster-infra.git
   cd aks-acr-cluster-infra
   ```

2. **Authenticate to Azure**

   ```bash
   az login
   az account set --subscription "<your-subscription-id>"
   ```

   Alternatively, export `ARM_SUBSCRIPTION_ID` in your shell or set `subscription_id` inside `environments/<env>/terraform.tfvars`.

3. **Review variables**

   Update `environments/dev/terraform.tfvars` (or `qa` / `prod`) with your preferred globally unique ACR name, region, VM size, or Kubernetes version.

4. **Initialize, validate, plan, and apply**

   Replace `dev` with `qa` or `prod` as needed. Saving the plan with `-out=tfplan` guarantees `terraform apply` executes the exact changes you reviewed.

   ```bash
   terraform -chdir=environments/dev init
   terraform -chdir=environments/dev validate
   terraform -chdir=environments/dev plan -out=tfplan
   terraform -chdir=environments/dev apply tfplan
   ```

5. **Connect to the AKS cluster**

   ```bash
   az aks get-credentials \
     --resource-group rg-aks-acr-dev-eus \
     --name aks-dev-eus-001

   kubectl get nodes
   ```

6. **Tear down resources** (when no longer needed)

   ```bash
   terraform -chdir=environments/dev destroy
   ```

---

## Outputs

Each environment exposes the following outputs after applying:

- `azure_context` — Active tenant ID, subscription ID, and subscription display name.
- `resource_groups` — Created resource group metadata (`id`, `name`, `location`, `tags`).
- `acrs` — Created ACR metadata including `login_server` for image pushes/pulls.
- `aks_clusters` — Cluster metadata including `fqdn`, `kubernetes_version`, and identity IDs.
- `latest_kubernetes_versions` — Latest non-preview Kubernetes versions resolved per location.
- `acr_role_assignments` — Created RBAC role assignments linking AKS kubelet identities to ACR.

Inspect outputs anytime with:

```bash
terraform -chdir=environments/dev output
```

---

## Optional: Remote State Backend

For team workflows and CI/CD pipelines, uncomment the `backend "azurerm"` block in `environments/<env>/providers.tf` and point it to a pre-created Azure Storage Account with separate state keys per environment:

```hcl
backend "azurerm" {
  resource_group_name  = "rg-tfstate-dev"
  storage_account_name = "sttfstatedev001"
  container_name       = "tfstate"
  key                  = "dev.terraform.tfstate"
}
```

Then re-run `terraform -chdir=environments/<env> init -reconfigure`.

---

## Security & Best Practices

- **Never commit state or plan files:** `.gitignore` already excludes `.terraform/`, `*.tfstate*`, `*.tfplan`, `tfplan`, crash logs, and override files.
- **Avoid hardcoding subscription IDs in shared repos:** Prefer `ARM_SUBSCRIPTION_ID` or `az account set` instead of committing environment-specific subscription IDs in `terraform.tfvars`.
- **Keep `kubernetes_version` pinned in production:** While automatic resolution is convenient for learning and dev clusters, explicitly pinning `kubernetes_version` in `prod` prevents unexpected upgrades during future applies.
- **Passwordless pulls:** Workloads on AKS pull directly from `<acr-name>.azurecr.io` using the assigned `AcrPull` kubelet identity—no Kubernetes `imagePullSecrets` required.

---

## License

This project is licensed under the [MIT License](LICENSE).
