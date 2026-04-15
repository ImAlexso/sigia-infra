# Cloud Infrastructure — Project 1204

Infrastructure as Code (IaC) for a cloud-based incident management platform, deployed on Microsoft Azure using Terraform.

This project provisions a complete backend infrastructure, including networking, security, data storage, container registry, monitoring, and AI integration.

## Goals

- Modular and reusable Terraform architecture
- Environment-based deployments (dev, pre, pro)
- Secure-by-default infrastructure (private endpoints, RBAC, managed identity)
- Fully reproducible deployments
- Ready for CI/CD integration

---

## Architecture Overview

The infrastructure includes:

### Compute

- Azure App Service (Linux)
- Azure App Service Plan
- Container-based deployment using Azure Container Registry (ACR)

### Data

- Azure SQL Server
- Azure SQL Database

### Storage

- Azure Storage Account
- Blob container for attachments

### Security

- Azure Key Vault
- Managed Identity
- RBAC-based access control

### Networking

- Virtual Network (VNet)
- Subnets (App integration, Private Endpoints)
- Private Endpoints for all core services
- Private DNS Zones

### Monitoring

- Log Analytics Workspace
- Application Insights

### AI

- Azure OpenAI (for incident classification)

---

## Project Structure

infra/
├── versions.tf
├── providers.tf
├── backend.tf
├── variables.tf
├── locals.tf
├── main.tf
├── outputs.tf
├── output_file.tf
├── environments/
│ ├── dev/
│ │ ├── backend.hcl
│ │ └── terraform.tfvars
│ ├── pre/
│ └── pro/
└── scripts/

---

## Environments

Each environment is configured independently:

- `dev` → development
- `pre` → staging / pre-production
- `pro` → production

Differences are defined via:

- `terraform.tfvars`
- `backend.hcl`

---

## Deployment

Example for DEV environment:

```bash
terraform init -reconfigure -backend-config="environments/dev/backend.hcl"
terraform plan -var-file="environments/dev/terraform.tfvars"
terraform apply

Or using scripts:

./scripts/deploy-dev.sh
Terraform State

Remote state is stored in an Azure Storage Account using the azurerm backend.

Each environment uses a separate state key.

Outputs

The deployment exposes key outputs such as:

App Service URL
SQL Server and database
Storage account and container
Key Vault
ACR login server
OpenAI endpoint

An additional outputs.md file is generated for quick reference.

Notes
No secrets are hardcoded
All sensitive values are stored in Key Vault
Access is managed via Managed Identity and RBAC
Infrastructure is fully reproducible across environments
```
