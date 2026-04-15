# =========================================================
# Variables generales del bootstrap
# =========================================================

variable "subscription_id" {
  description = "ID de la suscripción de Azure donde se desplegarán los recursos."
  type        = string
}

variable "location" {
  description = "Región de Azure donde se crearán los recursos."
  type        = string
  default     = "westeurope"
}

variable "location_short" {
  description = "Abreviatura de la región para el naming de los recursos."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]+$", var.location_short))
    error_message = "location_short solo puede contener letras minúsculas y números."
  }
}

variable "project_name" {
  description = "Nombre corto del proyecto."
  type        = string
}

variable "environment" {
  description = "Entorno de despliegue."
  type        = string

  validation {
    condition     = contains(["dev", "pre", "pro"], var.environment)
    error_message = "El entorno debe ser dev, pre o pro."
  }
}

variable "state_container_name" {
  description = "Nombre del container donde se guardará el estado remoto de Terraform."
  type        = string
  default     = "tfstate"
}

variable "name_suffix" {
  description = "Sufijo opcional para ayudar a construir nombres globalmente únicos en recursos como Storage Account."
  type        = string
  default     = ""

  validation {
    condition     = can(regex("^[a-z0-9]*$", var.name_suffix))
    error_message = "name_suffix solo puede contener letras minúsculas y números."
  }
}