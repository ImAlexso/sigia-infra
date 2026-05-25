# =========================================================
# Data sources
# =========================================================

data "azurerm_client_config" "current" {}

# =========================================================
# Random secrets
# =========================================================

resource "random_password" "sql_password" {
  length           = 20
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "random_password" "jwt_secret" {
  length           = 48
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# =========================================================
# Resource Group
# =========================================================

module "resource_group" {
  source = "git::https://dev.azure.com/sigia-tfg/SIGIA/_git/sigia-modules//modules/resource-group?ref=v1.1.6"

  name     = local.rg_name
  location = var.location
  tags     = local.common_tags
}

# =========================================================
# Network
# =========================================================

module "network" {
  source = "git::https://dev.azure.com/sigia-tfg/SIGIA/_git/sigia-modules//stacks/network-core?ref=v1.1.6"

  resource_group_name           = module.resource_group.name
  location                      = var.location
  virtual_network_name          = local.vnet_name
  virtual_network_address_space = [var.vnet_cidr]

  app_integration_subnet_name = local.snet_app_name
  app_integration_subnet_cidr = var.app_integration_subnet_cidr

  private_endpoints_subnet_name = local.snet_pe_name
  private_endpoints_subnet_cidr = var.private_endpoints_subnet_cidr

  private_dns_zone_names = {
    sql       = local.pdns_sql_name
    blob      = local.pdns_blob_name
    key_vault = local.pdns_kv_name
    acr       = local.pdns_acr_name
    openai    = local.pdns_openai_name
  }

  private_dns_zone_link_names = {
    sql       = local.dns_link_sql_name
    blob      = local.dns_link_blob_name
    key_vault = local.dns_link_kv_name
    acr       = local.dns_link_acr_name
    openai    = local.dns_link_openai_name
  }

  tags = local.common_tags
}

# =========================================================
# Monitoring
# =========================================================

module "monitoring" {
  source = "git::https://dev.azure.com/sigia-tfg/SIGIA/_git/sigia-modules//stacks/monitoring-stack?ref=v1.1.6"

  resource_group_name          = module.resource_group.name
  location                     = var.location
  log_analytics_workspace_name = local.law_name
  application_insights_name    = local.appi_name

  tags = local.common_tags
}

# =========================================================
# Security - Key Vault + private endpoint
# =========================================================

module "security" {
  source = "git::https://dev.azure.com/sigia-tfg/SIGIA/_git/sigia-modules//stacks/security-stack?ref=v1.1.6"

  resource_group_name             = module.resource_group.name
  location                        = var.location
  tenant_id                       = data.azurerm_client_config.current.tenant_id
  key_vault_name                  = local.kv_name
  public_network_access_enabled   = true
  private_endpoint_name           = local.pe_kv_name
  private_endpoints_subnet_id     = module.network.private_endpoints_subnet_id
  key_vault_private_dns_zone_id   = module.network.private_dns_zone_ids.key_vault
  private_service_connection_name = local.psc_kv_name
  role_assignments = [
    {
      role_definition_name = "Key Vault Secrets Officer"
      principal_id         = data.azurerm_client_config.current.object_id
    }
  ]

  tags = local.common_tags
}

# =========================================================
# Data - SQL + private endpoint
# =========================================================

module "data" {
  source = "git::https://dev.azure.com/sigia-tfg/SIGIA/_git/sigia-modules//stacks/data-stack?ref=v1.1.6"

  resource_group_name             = module.resource_group.name
  location                        = var.location
  sql_server_name                 = local.sql_name
  administrator_login             = var.sql_admin_username
  administrator_login_password    = random_password.sql_password.result
  public_network_access_enabled   = false
  sql_database_name               = local.db_name
  sql_database_sku_name           = var.sql_db_sku_name
  private_endpoint_name           = local.pe_sql_name
  private_endpoints_subnet_id     = module.network.private_endpoints_subnet_id
  sql_private_dns_zone_id         = module.network.private_dns_zone_ids.sql
  private_service_connection_name = local.psc_sql_name

  tags = local.common_tags
}

# =========================================================
# Storage - attachments + blob private endpoint
# =========================================================

module "storage" {
  source = "git::https://dev.azure.com/sigia-tfg/SIGIA/_git/sigia-modules//stacks/storage-stack?ref=v1.1.6"

  resource_group_name             = module.resource_group.name
  location                        = var.location
  storage_account_name            = local.st_name
  container_name                  = var.attachment_container_name
  public_network_access_enabled   = false
  private_endpoint_name           = local.pe_blob_name
  private_endpoints_subnet_id     = module.network.private_endpoints_subnet_id
  blob_private_dns_zone_id        = module.network.private_dns_zone_ids.blob
  private_service_connection_name = local.psc_blob_name

  tags = local.common_tags
}

# =========================================================
# Container Registry - ACR + private endpoint
# =========================================================

module "acr" {
  source = "git::https://dev.azure.com/sigia-tfg/SIGIA/_git/sigia-modules//stacks/container-registry-stack?ref=v1.1.6"

  resource_group_name           = module.resource_group.name
  location                      = var.location
  container_registry_name       = local.acr_name
  sku                           = var.acr_sku
  public_network_access_enabled = true
  enable_private_endpoint       = false

  private_endpoint_name           = local.pe_acr_name
  private_endpoints_subnet_id     = module.network.private_endpoints_subnet_id
  acr_private_dns_zone_id         = module.network.private_dns_zone_ids.acr
  private_service_connection_name = local.psc_acr_name

  tags = local.common_tags
}

# =========================================================
# AI - Azure OpenAI + private endpoint
# =========================================================

module "ai" {
  source = "git::https://dev.azure.com/sigia-tfg/SIGIA/_git/sigia-modules//stacks/ai-stack?ref=v1.1.6"

  resource_group_name             = module.resource_group.name
  location                        = var.ai_location
  openai_account_name             = local.openai_name
  custom_subdomain_name           = local.openai_name
  deployment_name                 = var.ai_deployment_name
  model_name                      = var.ai_model_name
  model_version                   = var.ai_model_version
  public_network_access_enabled   = false
  private_endpoint_name           = local.pe_openai_name
  private_endpoints_subnet_id     = module.network.private_endpoints_subnet_id
  openai_private_dns_zone_id      = module.network.private_dns_zone_ids.openai
  private_service_connection_name = local.psc_openai_name

  tags = local.common_tags
}

# =========================================================
# Key Vault secrets
# =========================================================

resource "azurerm_key_vault_secret" "sql_admin_password" {
  name         = var.kv_sql_secret_name
  value        = random_password.sql_password.result
  key_vault_id = module.security.key_vault_id

  depends_on = [module.security]
}

resource "azurerm_key_vault_secret" "jwt_secret" {
  name         = var.kv_jwt_secret_name
  value        = random_password.jwt_secret.result
  key_vault_id = module.security.key_vault_id

  depends_on = [module.security]
}

resource "azurerm_key_vault_secret" "ai_api_key" {
  name         = var.kv_ai_api_key_secret_name
  value        = module.ai.openai_primary_access_key
  key_vault_id = module.security.key_vault_id

  depends_on = [module.security]
}

resource "azurerm_key_vault_secret" "blob_connection_string" {
  name         = var.kv_blob_connection_string_secret_name
  value        = module.storage.storage_account_primary_connection_string
  key_vault_id = module.security.key_vault_id

  depends_on = [module.security]
}

# =========================================================
# App Service Plan + Linux Web App
# =========================================================

module "app" {
  source = "git::https://dev.azure.com/sigia-tfg/SIGIA/_git/sigia-modules//stacks/app-stack?ref=v1.1.6"

  resource_group_name       = module.resource_group.name
  location                  = var.location
  app_service_plan_name     = local.asp_name
  sku_name                  = var.app_service_plan_sku
  linux_web_app_name        = local.app_name
  virtual_network_subnet_id = module.network.app_integration_subnet_id

  site_config = {
    always_on     = true
    http2_enabled = true


    health_check_path                 = "/actuator/health"
    health_check_eviction_time_in_min = 2

    vnet_route_all_enabled                  = true
    container_registry_use_managed_identity = true

    application_stack = {
      docker_image_name   = "${var.container_image_name}:${var.container_image_tag}"
      docker_registry_url = "https://${module.acr.login_server}"
    }
  }

  app_settings = {
    WEBSITES_PORT = var.app_websites_port

    SPRING_PROFILES_ACTIVE = var.environment

    DB_URL      = "jdbc:sqlserver://${module.data.sql_fully_qualified_domain_name}:1433;database=${module.data.sql_database_name};encrypt=true;trustServerCertificate=false;hostNameInCertificate=*.database.windows.net;loginTimeout=30;"
    DB_USERNAME = var.sql_admin_username
    DB_PASSWORD = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault_secret.sql_admin_password.versionless_id})"

    AZURE_BLOB_CONNECTION_STRING = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault_secret.blob_connection_string.versionless_id})"
    AZURE_BLOB_CONTAINER         = module.storage.storage_container_name

    APP_AI_ENABLED         = tostring(var.ai_enabled)
    APP_AI_TIMEOUT_MS      = tostring(var.ai_timeout_ms)
    APP_AI_ENDPOINT        = module.ai.openai_endpoint
    APP_AI_DEPLOYMENT_NAME = module.ai.deployment_name
    APP_AI_API_KEY         = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault_secret.ai_api_key.versionless_id})"
    APP_AI_API_VERSION     = "2024-10-21"

    JWT_SECRET = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault_secret.jwt_secret.versionless_id})"

    APPLICATIONINSIGHTS_CONNECTION_STRING = module.monitoring.application_insights_connection_string
  }

  key_vault_id          = module.security.key_vault_id
  storage_account_id    = module.storage.storage_account_id
  container_registry_id = module.acr.container_registry_id

  tags = local.common_tags

  depends_on = [
    azurerm_key_vault_secret.sql_admin_password,
    azurerm_key_vault_secret.jwt_secret,
    azurerm_key_vault_secret.ai_api_key,
    azurerm_key_vault_secret.blob_connection_string
  ]
}
