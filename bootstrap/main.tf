# =========================================================
# Locals
# =========================================================

locals {
  # Base común para el naming de recursos
  name_base = "${var.project_name}-${var.environment}"

  # Nombres de recursos
  rg_name = "rg-tfstate-${local.name_base}-${var.location_short}"

  # Storage Account:
  # - debe ir en minúsculas
  # - sin guiones
  # - debe ser globalmente único en Azure
  st_name = lower("st${var.environment}${var.name_suffix}${var.location_short}")

  # Tags comunes
  common_tags = {
    environment = var.environment
    project     = var.project_name
    managed_by  = "terraform"
    purpose     = "terraform-state"
  }
}

# =========================================================
# Resource Group para el estado remoto de Terraform
# =========================================================

resource "azurerm_resource_group" "tfstate" {
  name     = local.rg_name
  location = var.location
  tags     = local.common_tags
}

# =========================================================
# Storage Account para almacenar el tfstate remoto
# =========================================================

resource "azurerm_storage_account" "tfstate" {
  name                     = local.st_name
  resource_group_name      = azurerm_resource_group.tfstate.name
  location                 = azurerm_resource_group.tfstate.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false

  tags = local.common_tags
}

# =========================================================
# Container privado para guardar el terraform.tfstate
# =========================================================

resource "azurerm_storage_container" "tfstate" {
  name                  = var.state_container_name
  storage_account_id    = azurerm_storage_account.tfstate.id
  container_access_type = "private"
}