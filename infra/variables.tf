# =========================================================
# General deployment variables
# =========================================================

variable "subscription_id" {
  description = "Azure subscription ID where the resources will be deployed."
  type        = string
}

variable "project_name" {
  description = "Short project name used in the naming convention."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]+$", var.project_name))
    error_message = "project_name can only contain lowercase letters and numbers."
  }
}

variable "location" {
  description = "Azure region where the resources will be deployed."
  type        = string
  default     = "westeurope"
}

variable "location_short" {
  description = "Short Azure region code used for resource naming."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]+$", var.location_short))
    error_message = "location_short can only contain lowercase letters and numbers."
  }
}

variable "environment" {
  description = "Deployment environment."
  type        = string

  validation {
    condition     = contains(["dev", "pre", "pro"], var.environment)
    error_message = "environment must be one of: dev, pre, pro."
  }
}

# =========================================================
# Network variables
# =========================================================

variable "vnet_cidr" {
  description = "Main CIDR block for the virtual network."
  type        = string
  default     = "10.20.0.0/16"

  validation {
    condition     = can(cidrhost(var.vnet_cidr, 0))
    error_message = "vnet_cidr must be a valid CIDR block."
  }
}

variable "app_integration_subnet_cidr" {
  description = "CIDR block for the App Service integration subnet."
  type        = string
  default     = "10.20.1.0/24"

  validation {
    condition     = can(cidrhost(var.app_integration_subnet_cidr, 0))
    error_message = "app_integration_subnet_cidr must be a valid CIDR block."
  }
}

variable "private_endpoints_subnet_cidr" {
  description = "CIDR block for the private endpoints subnet."
  type        = string
  default     = "10.20.2.0/24"

  validation {
    condition     = can(cidrhost(var.private_endpoints_subnet_cidr, 0))
    error_message = "private_endpoints_subnet_cidr must be a valid CIDR block."
  }
}

# =========================================================
# SQL and Key Vault variables
# =========================================================

variable "sql_admin_username" {
  description = "Administrator username for Azure SQL Server."
  type        = string
  default     = "sqladmin"

  validation {
    condition     = length(var.sql_admin_username) >= 3 && length(var.sql_admin_username) <= 16
    error_message = "sql_admin_username must be between 3 and 16 characters."
  }
}

variable "sql_db_sku_name" {
  description = "SKU name for the Azure SQL Database."
  type        = string
  default     = "Basic"
}

variable "kv_sql_secret_name" {
  description = "Key Vault secret name for the SQL administrator password."
  type        = string
  default     = "sql-admin-password"
}

variable "kv_jwt_secret_name" {
  description = "Key Vault secret name for the JWT secret."
  type        = string
  default     = "jwt-secret"
}

variable "kv_ai_api_key_secret_name" {
  description = "Key Vault secret name for the Azure OpenAI API key."
  type        = string
  default     = "ai-api-key"
}

variable "kv_blob_connection_string_secret_name" {
  description = "Name of the Key Vault secret that stores the Blob connection string."
  type        = string
  default     = "blob-connection-string"
}

# =========================================================
# Storage variables
# =========================================================

variable "attachment_container_name" {
  description = "Name of the blob container used for attachments."
  type        = string
  default     = "attachments"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.attachment_container_name))
    error_message = "attachment_container_name can only contain lowercase letters, numbers and hyphens."
  }
}

# =========================================================
# App Service / container variables
# =========================================================

variable "app_service_plan_sku" {
  description = "SKU of the App Service Plan."
  type        = string
  default     = "B1"
}

variable "app_websites_port" {
  description = "Port exposed by the containerized backend application."
  type        = string
  default     = "8080"

  validation {
    condition     = can(regex("^[0-9]{2,5}$", var.app_websites_port))
    error_message = "app_websites_port must be a valid numeric port."
  }
}

variable "container_image_name" {
  description = "Name of the backend container image stored in ACR."
  type        = string
  default     = "backend"
}

variable "container_image_tag" {
  description = "Tag of the backend container image stored in ACR."
  type        = string
  default     = "latest"
}

# =========================================================
# Azure OpenAI variables
# =========================================================

variable "ai_location" {
  description = "Azure region where Azure OpenAI will be deployed."
  type        = string
  default     = "westeurope"
}

variable "ai_model_name" {
  description = "Azure OpenAI model name."
  type        = string
  default     = "gpt-4.1-mini"
}

variable "ai_model_version" {
  description = "Azure OpenAI model version."
  type        = string
  default     = "2025-04-14"
}

variable "ai_deployment_name" {
  description = "Azure OpenAI deployment name."
  type        = string
  default     = "incident-classifier"
}

variable "ai_enabled" {
  description = "Whether the AI integration is enabled."
  type        = bool
  default     = false
}

variable "ai_timeout_ms" {
  description = "Timeout in milliseconds for the AI integration."
  type        = number
  default     = 3000

  validation {
    condition     = var.ai_timeout_ms > 0
    error_message = "ai_timeout_ms must be greater than 0."
  }
}

# =========================================================
# ACR variables
# =========================================================

variable "acr_sku" {
  description = "SKU of the Azure Container Registry."
  type        = string
  default     = "Basic"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.acr_sku)
    error_message = "acr_sku must be one of: Basic, Standard, Premium."
  }
}
