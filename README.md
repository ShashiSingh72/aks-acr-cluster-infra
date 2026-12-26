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

- **`dev`**: `Basic` ACR, `Free` AKS tier, 1 × `Standard_D2s_v3` node.
- **`qa`**: `Standard` ACR, `Free` AKS tier, 2 × `Standard_D2s_v3` nodes.
- **`prod`**: `Premium` ACR, `Standard` AKS tier, autoscaling 2–5 × `Standard_D4s_v3` nodes.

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
   az aks get-credentials --resource-group rg-aks-acr-dev-eus --name aks-dev-eus-001
   kubectl get nodes
   ```

5. **Clean up**

   ```bash
   terraform -chdir=environments/dev destroy
   ```

## Notes

- Remote state (`azurerm` backend) is included as a commented template in each environment's `providers.tf`.
- `.gitignore` excludes `.terraform/`, state files (`*.tfstate*`), and saved plans (`*.tfplan`, `tfplan`).

## License

Licensed under the [MIT License](LICENSE).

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

- **`dev`**: `Basic` ACR, `Free` AKS tier, 1 × `Standard_D2s_v3` node.
- **`qa`**: `Standard` ACR, `Free` AKS tier, 2 × `Standard_D2s_v3` nodes.
- **`prod`**: `Premium` ACR, `Standard` AKS tier, autoscaling 2–5 × `Standard_D4s_v3` nodes.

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
   az aks get-credentials --resource-group rg-aks-acr-dev-eus --name aks-dev-eus-001
   kubectl get nodes
   ```

5. **Clean up**

   ```bash
   terraform -chdir=environments/dev destroy
   ```

## Notes

- Remote state (`azurerm` backend) is included as a commented template in each environment's `providers.tf`.
- `.gitignore` excludes `.terraform/`, state files (`*.tfstate*`), and saved plans (`*.tfplan`, `tfplan`).

## License

Licensed under the [MIT License](LICENSE).
