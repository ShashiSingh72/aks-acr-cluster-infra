# aks-acr-cluster-infra

This repository contains simple, modular **Terraform** code to set up **Azure Kubernetes Service (AKS)** and **Azure Container Registry (ACR)** on Microsoft Azure for `dev`, `qa`, and `prod` environments.

## What It Creates

- **Resource Group** to hold all environment resources.
- **Azure Container Registry (ACR)** with admin login disabled for better security.
- **AKS Cluster** with a `SystemAssigned` managed identity, Azure CNI networking, and automatic lookup of the latest non-preview Kubernetes version.
- **RBAC Role Assignment (`AcrPull`)** so AKS can pull container images directly from ACR without passwords or image pull secrets.

## Folder Structure

```text
├── environments/
│   ├── dev/        # Development environment
│   ├── qa/         # QA environment
│   └── prod/       # Production environment
└── modules/
    ├── resource_group/
    ├── acr/
    ├── aks/
    └── role_assignment/
```

## Environments

- **`dev`**: `Basic` ACR, `Free` AKS tier, autoscaling 1–2 × `Standard_D2s_v4` nodes.
- **`qa`**: `Standard` ACR, `Free` AKS tier, autoscaling 1–2 × `Standard_D2s_v4` nodes.
- **`prod`**: `Premium` ACR, `Standard` AKS tier, autoscaling 1–2 × `Standard_D2s_v4` nodes.

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) `>= 1.5.0`
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) (`az`)
- An Azure subscription with permissions to create resources and assign roles

## How to Use

1. **Login to Azure**

   ```bash
   az login
   az account set --subscription "<your-subscription-id>"
   ```

2. **Check your variables**

   Update `environments/dev/terraform.tfvars` (or `qa` / `prod`). ACR names must be globally unique across Azure (5–50 alphanumeric characters).

3. **Deploy the infrastructure**

   ```bash
   terraform -chdir=environments/dev init
   terraform -chdir=environments/dev validate
   terraform -chdir=environments/dev plan -out=tfplan
   terraform -chdir=environments/dev apply tfplan
   ```

4. **Connect to the cluster**

   ```bash
   az aks get-credentials --resource-group rg-aks-acr-dev-cin --name aks-dev-cin-001
   kubectl get nodes
   ```

5. **Clean up**

   ```bash
   terraform -chdir=environments/dev destroy
   ```

## CI/CD Workflows

- **Terraform CI** (`.github/workflows/terraform-ci.yml`): Runs automatically on every push and pull request to `main`. Checks `terraform fmt` and runs `terraform init -backend=false` + `terraform validate` across `dev`, `qa`, and `prod`.
- **Terraform Deploy** (`.github/workflows/terraform-deploy.yml`): Runs automatically against `dev` (`terraform plan -out=tfplan` and `apply tfplan`) whenever changes under `environments/dev/**` or `modules/**` are pushed to `main`, and can be triggered manually from the **Actions** tab to `plan` or `apply` for `dev`, `qa`, or `prod`. Requires `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_SUBSCRIPTION_ID` secrets and the remote `azurerm` backend enabled in `providers.tf`.

## Notes

- Remote state (`azurerm` backend) is included as a commented template in each environment's `providers.tf`.
- `.gitignore` excludes `.terraform/`, state files (`*.tfstate*`), and saved plans (`*.tfplan`, `tfplan`).

## License

Licensed under the [MIT License](LICENSE).
