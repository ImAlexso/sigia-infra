# SIGIA Cloud Infrastructure

Infrastructure as Code (IaC) for **SIGIA**, a cloud-based incident management platform deployed on **Microsoft Azure** using **Terraform** and **Azure DevOps**.

The infrastructure provisions the cloud foundation required by the backend platform, including networking, security, data storage, container registry, monitoring, and AI integration.

---

## Goals

- Modular and reusable Terraform architecture
- Environment-based deployments (`dev`, `pre`, `pro`)
- Remote Terraform state stored in Azure Storage
- Secure-by-default infrastructure using RBAC, Managed Identity and Private Endpoints
- CI/CD-ready deployment through Azure DevOps Pipelines
- Reproducible infrastructure across environments

---

## Architecture Overview

### Compute

| Service | Description |
|---------|-------------|
| Azure App Service for Linux | Hosts the backend application |
| Azure App Service Plan | Defines the compute tier |
| Azure Container Registry | Stores container images for deployment |

### Data

| Service | Description |
|---------|-------------|
| Azure SQL Server | Database server |
| Azure SQL Database | Application database |

### Storage

| Service | Description |
|---------|-------------|
| Azure Storage Account | General purpose storage |
| Blob Container | Stores application attachments |

### Security

| Service | Description |
|---------|-------------|
| Azure Key Vault | Stores secrets and sensitive configuration |
| Managed Identity | Passwordless access between Azure services |
| RBAC | Role-based access control across all resources |

### Networking

| Service | Description |
|---------|-------------|
| Virtual Network | Isolated network for all resources |
| App Integration Subnet | Subnet for App Service VNet integration |
| Private Endpoint Subnet | Subnet for private endpoint NICs |
| Private Endpoints | Private connectivity for core services |
| Private DNS Zones | DNS resolution for private endpoints |

### Monitoring

| Service | Description |
|---------|-------------|
| Log Analytics Workspace | Centralized log collection |
| Application Insights | Application performance monitoring |

### AI

| Service | Description |
|---------|-------------|
| Azure OpenAI | Intelligent incident support and classification |

---

## Repository Structure

```text
.
├── bootstrap/
│   ├── main.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars
│
├── infra/
│   ├── versions.tf
│   ├── providers.tf
│   ├── backend.tf
│   ├── variables.tf
│   ├── locals.tf
│   ├── main.tf
│   ├── outputs.tf
│   ├── output_file.tf
│   └── environments/
│       ├── dev/
│       │   ├── backend.hcl
│       │   └── terraform.tfvars
│       ├── pre/
│       │   ├── backend.hcl
│       │   └── terraform.tfvars
│       └── pro/
│           ├── backend.hcl
│           └── terraform.tfvars
│
├── .pipelines/
│   ├── deploy-pipeline.yml
│   └── templates/
│
└── scripts/
```

---

## Terraform State

Remote state is stored in a dedicated Azure Storage Account created by the bootstrap configuration. The backend is shared across environments, with isolated state per environment.

| Resource | Value |
|----------|-------|
| Resource Group | `rg-tfstate-sigia-we` |
| Storage Account | `stsigiawe` |
| Container | `tfstate` |

State keys per environment:

```text
sigia/dev/terraform.tfstate
sigia/pre/terraform.tfstate
sigia/pro/terraform.tfstate
```

---

## Bootstrap

The `bootstrap/` folder creates the remote backend required by Terraform. It must be executed **once** before deploying the main infrastructure.

```bash
terraform -chdir=bootstrap init
terraform -chdir=bootstrap plan
terraform -chdir=bootstrap apply
```

> The local bootstrap state is not part of the main infrastructure state and must not be committed to the repository.

---

## Environments

| Environment | Branch | Purpose |
|-------------|--------|---------|
| `dev` | feature branches | Development |
| `pre` | — | Pre-production |
| `pro` | `main` | Production |

Each environment has its own `terraform.tfvars`, `backend.hcl` and isolated Terraform state key.

---

## Local Terraform Commands

> The infrastructure is intended to be applied through Azure DevOps Pipelines. Local execution should be used only for development and validation purposes.

Example for the production environment:

```bash
terraform -chdir=infra init -reconfigure \
  -backend-config="environments/pro/backend.hcl"

terraform -chdir=infra plan \
  -var-file="environments/pro/terraform.tfvars"
```

---

## CI/CD

The pipeline is defined at `.pipelines/deploy-pipeline.yml`.

```
feature/* → Pull Request → main → production deployment
```

- Pull requests to `main` trigger Terraform **validation** and **plan**
- Production deployments are controlled through the Azure DevOps environment `sigia-pro`
- Manual approval can be enforced before applying infrastructure changes

---

## Terraform Modules

Reusable modules are stored in a separate Azure DevOps repository: **`sigia-modules`**

Modules are referenced using **Git tags**, ensuring stable and reproducible deployments across environments.

---

## Outputs

After deployment, the following values are exposed:

| Output | Description |
|--------|-------------|
| `app_service_url` | URL of the deployed App Service |
| `sql_server_name` | Azure SQL Server name |
| `sql_database_name` | Azure SQL Database name |
| `storage_account_name` | Storage Account name |
| `blob_container_name` | Blob container name |
| `key_vault_name` | Key Vault name |
| `acr_login_server` | Azure Container Registry login server |
| `openai_endpoint` | Azure OpenAI endpoint |

An `outputs.md` file can be generated after deployment for quick reference.

---

## Security

- No secrets are hardcoded in the repository
- Sensitive values are stored in **Azure Key Vault**
- Application access uses **Managed Identity** where possible
- Access control is managed through **Azure RBAC**
- Core services use **Private Endpoints**
- Terraform state is stored in a **private Azure Storage container**

---

## Related Repositories

| Repository | Description |
|------------|-------------|
| `sigia-backend` | Backend application code |
| `sigia-frontend` | Frontend application code |
| `sigia-android` | Android application code |
| `sigia-modules` | Reusable Terraform modules |