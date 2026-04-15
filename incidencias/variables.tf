# =========================================================
# Variables generales del despliegue
# =========================================================

variable "subscription_id" {
  description = "ID de la suscripción de Azure donde se crearán los recursos."
  type        = string
}

variable "location" {
  description = "Región de Azure donde se desplegarán los recursos."
  type        = string
  default     = "westeurope"
}

variable "location_short" {
  description = "Abreviatura de la región para estandarizar el naming de los recursos."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]+$", var.location_short))
    error_message = "location_short solo puede contener letras minúsculas y números."
  }
}

variable "environment" {
  description = "Nombre del entorno de despliegue."
  type        = string

  validation {
    condition     = contains(["dev", "pre", "pro"], var.environment)
    error_message = "El entorno debe ser: dev, pre o pro."
  }
}

variable "project_name" {
  description = "Nombre corto del proyecto que se usará como prefijo en los recursos."
  type        = string
}

variable "name_suffix" {
  description = "Sufijo corto para ayudar a construir nombres globalmente únicos en recursos como Storage Account, Key Vault, SQL Server y App Service."
  type        = string
  default     = "alex"

  validation {
    condition     = can(regex("^[a-z0-9]+$", var.name_suffix))
    error_message = "name_suffix solo puede contener letras minúsculas y números."
  }
}

# =========================================================
# Variables de red
# =========================================================

variable "vnet_cidr" {
  description = "CIDR principal de la VNet."
  type        = string
  default     = "10.20.0.0/16"
}

variable "app_integration_subnet_cidr" {
  description = "CIDR de la subnet para integración del App Service."
  type        = string
  default     = "10.20.1.0/24"
}

variable "private_endpoints_subnet_cidr" {
  description = "CIDR de la subnet para Private Endpoints."
  type        = string
  default     = "10.20.2.0/24"
}

# =========================================================
# Variables de Azure SQL y Key Vault
# =========================================================
variable "alex_object_id" {
  type = string
}
variable "sql_admin_username" {
  description = "Nombre del usuario administrador del servidor SQL."
  type        = string
  default     = "sqladmin"
}

variable "sql_db_sku_name" {
  description = "SKU de la base de datos Azure SQL."
  type        = string
  default     = "Basic"
}

variable "kv_sql_secret" {
  description = "Nombre del secreto donde se guardará la contraseña del servidor SQL en Key Vault."
  type        = string
  default     = "sql-admin-password"
}

variable "kv_jwt_secret" {
  description = "Nombre del secreto JWT en Key Vault."
  type        = string
  default     = "jwt-secret"
}

variable "kv_ai_api_key_secret" {
  description = "Nombre del secreto de API key de IA en Key Vault."
  type        = string
  default     = "ai-api-key"
}

# =========================================================
# Variables de Storage
# =========================================================

variable "attachment_container_name" {
  description = "Nombre del container de adjuntos."
  type        = string
  default     = "incident-attachments"
}

# =========================================================
# Variables de App Service / Web App
# =========================================================

variable "app_service_plan_sku" {
  description = "SKU del App Service Plan que alojará la Web App."
  type        = string
  default     = "B1"
}

variable "app_websites_port" {
  description = "Puerto en el que escuchará la aplicación desplegada en la Web App."
  type        = string
  default     = "8080"
}

variable "java_version" {
  description = "Versión de Java para la Linux Web App."
  type        = string
  default     = "17"
}

# =========================================================
# Variables de IA
# =========================================================

variable "ai_location" {
  description = "Región para Azure OpenAI"
  type        = string
  default     = "westeurope"
}

variable "ai_model_name" {
  description = "Nombre del modelo Azure OpenAI"
  type        = string
  default     = "gpt-4.1-mini"
}

variable "ai_model_version" {
  description = "Versión del modelo Azure OpenAI"
  type        = string
  default     = "2025-04-14"
}

variable "ai_deployment_name" {
  description = "Nombre del deployment de Azure OpenAI"
  type        = string
  default     = "incident-classifier"
}
variable "ai_enabled" {
  description = "Activa o no la integración IA."
  type        = bool
  default     = false
}

variable "ai_timeout_ms" {
  description = "Timeout en milisegundos para la integración IA."
  type        = number
  default     = 3000
}

# =========================================================
# Variables del ACR
# =========================================================

variable "acr_sku" {
  description = "SKU del Azure Container Registry"
  type        = string
  default     = "Basic"
}

variable "use_container" {
  description = "Indica si el App Service debe usar imagen Docker desde ACR"
  type        = bool
  default     = false
}

variable "backend_image_name" {
  description = "Nombre de la imagen del backend en ACR"
  type        = string
  default     = "incidencias-backend"
}

variable "backend_image_tag" {
  description = "Tag de la imagen del backend en ACR"
  type        = string
  default     = "dev"
}
