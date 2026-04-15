# =========================================================
# Data sources
# =========================================================

data "azurerm_client_config" "current" {}

# =========================================================
# Random passwords and name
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

resource "random_string" "suffix" {
  length  = 4
  upper   = false
  special = false
}

# =========================================================
# Locals
# =========================================================

locals {
  # Base común para naming
  name_base = "${var.project_name}-${var.environment}-${var.location_short}"

  # Nombres de recursos con naming estándar
  rg_name   = "rg-${local.name_base}"
  vnet_name = "vnet-${local.name_base}"

  snet_app_name = "snet-app-int"
  snet_pe_name  = "snet-private-endpoints"

  asp_name = "asp-${local.name_base}"
  db_name  = "sqldb-${var.project_name}-${var.environment}"
  law_name = "law-${local.name_base}"
  ai_name  = "appi-${local.name_base}"

  pe_sql_name  = "pe-sql-${local.name_base}"
  pe_blob_name = "pe-blob-${local.name_base}"
  pe_kv_name   = "pe-kv-${local.name_base}"

  pdns_sql_name  = "privatelink.database.windows.net"
  pdns_blob_name = "privatelink.blob.core.windows.net"
  pdns_kv_name   = "privatelink.vaultcore.azure.net"

  # Recursos con restricciones de naming / unicidad global
  st_name  = lower("st${var.environment}${var.name_suffix}${var.location_short}${random_string.suffix.result}")
  kv_name  = lower("kv${var.environment}${var.name_suffix}${var.location_short}")
  sql_name = substr(lower("sql-${var.project_name}-${var.environment}-${var.location_short}-${var.name_suffix}"), 0, 63)
  app_name = substr(lower("app-${var.project_name}-${var.environment}-${var.location_short}-${var.name_suffix}"), 0, 60)
  acr_name = lower("acr${var.environment}${var.name_suffix}${var.location_short}${random_string.suffix.result}")

  openai_name = substr(lower("oai-${var.project_name}-${var.environment}-${var.location_short}-${var.name_suffix}"), 0, 60)

  attachment_container_name = var.attachment_container_name

  common_tags = {
    environment = var.environment
    project     = var.project_name
    managed_by  = "terraform"
    owner       = "alex"
    workload    = "tfg-incidencias"
  }

  spring_datasource_url = "jdbc:sqlserver://${azurerm_mssql_server.sql.fully_qualified_domain_name}:1433;database=${azurerm_mssql_database.db.name};encrypt=true;trustServerCertificate=false;hostNameInCertificate=*.database.windows.net;loginTimeout=30;"
}

# =========================================================
# Resource Group
# =========================================================

resource "azurerm_resource_group" "rg" {
  name     = local.rg_name
  location = var.location
  tags     = local.common_tags
}

# =========================================================
# Network
# =========================================================

resource "azurerm_virtual_network" "vnet" {
  name                = local.vnet_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = [var.vnet_cidr]

  tags = local.common_tags
}

resource "azurerm_subnet" "app_integration" {
  name                 = local.snet_app_name
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.app_integration_subnet_cidr]

  delegation {
    name = "appservice-delegation"

    service_delegation {
      name = "Microsoft.Web/serverFarms"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/action",
      ]
    }
  }
}

resource "azurerm_subnet" "private_endpoints" {
  name                 = local.snet_pe_name
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.private_endpoints_subnet_cidr]

  private_endpoint_network_policies = "Disabled"
}

# =========================================================
# Private DNS Zones
# =========================================================

resource "azurerm_private_dns_zone" "sql" {
  name                = local.pdns_sql_name
  resource_group_name = azurerm_resource_group.rg.name

  tags = local.common_tags
}

resource "azurerm_private_dns_zone" "blob" {
  name                = local.pdns_blob_name
  resource_group_name = azurerm_resource_group.rg.name

  tags = local.common_tags
}

resource "azurerm_private_dns_zone" "kv" {
  name                = local.pdns_kv_name
  resource_group_name = azurerm_resource_group.rg.name

  tags = local.common_tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "sql" {
  name                  = "link-sql-${local.name_base}"
  resource_group_name   = azurerm_resource_group.rg.name
  private_dns_zone_name = azurerm_private_dns_zone.sql.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
  registration_enabled  = false

  tags = local.common_tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "blob" {
  name                  = "link-blob-${local.name_base}"
  resource_group_name   = azurerm_resource_group.rg.name
  private_dns_zone_name = azurerm_private_dns_zone.blob.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
  registration_enabled  = false

  tags = local.common_tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "kv" {
  name                  = "link-kv-${local.name_base}"
  resource_group_name   = azurerm_resource_group.rg.name
  private_dns_zone_name = azurerm_private_dns_zone.kv.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
  registration_enabled  = false

  tags = local.common_tags
}

# =========================================================
# Monitoring
# =========================================================

resource "azurerm_log_analytics_workspace" "law" {
  name                = local.law_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = local.common_tags
}

resource "azurerm_application_insights" "appi" {
  name                = local.ai_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  workspace_id        = azurerm_log_analytics_workspace.law.id
  application_type    = "web"

  tags = local.common_tags
}

# =========================================================
# Key Vault
# =========================================================

resource "azurerm_key_vault" "kv" {
  name                = local.kv_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"

  rbac_authorization_enabled    = true
  public_network_access_enabled = true

  soft_delete_retention_days = 7
  purge_protection_enabled   = false

  tags = local.common_tags
}

resource "azurerm_role_assignment" "kv_secrets_officer_alex" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = var.alex_object_id
}

resource "azurerm_role_assignment" "kv_secrets_officer_current_executor" {
  count                = data.azurerm_client_config.current.object_id == var.alex_object_id ? 0 : 1
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_key_vault_secret" "sql_admin_password" {
  name         = var.kv_sql_secret
  value        = random_password.sql_password.result
  key_vault_id = azurerm_key_vault.kv.id

  depends_on = [
    azurerm_role_assignment.kv_secrets_officer_alex
  ]
}

resource "azurerm_key_vault_secret" "jwt_secret" {
  name         = var.kv_jwt_secret
  value        = random_password.jwt_secret.result
  key_vault_id = azurerm_key_vault.kv.id

  depends_on = [
    azurerm_role_assignment.kv_secrets_officer_alex
  ]
}

resource "azurerm_key_vault_secret" "ai_api_key" {
  name         = var.kv_ai_api_key_secret
  value        = azurerm_cognitive_account.openai.primary_access_key
  key_vault_id = azurerm_key_vault.kv.id

  depends_on = [
    azurerm_role_assignment.kv_secrets_officer_alex
  ]
}

# =========================================================
# Azure SQL Server + Database
# =========================================================

resource "azurerm_mssql_server" "sql" {
  name                         = local.sql_name
  resource_group_name          = azurerm_resource_group.rg.name
  location                     = azurerm_resource_group.rg.location
  version                      = "12.0"
  administrator_login          = var.sql_admin_username
  administrator_login_password = random_password.sql_password.result

  public_network_access_enabled = true

  tags = local.common_tags
}

resource "azurerm_mssql_database" "db" {
  name           = local.db_name
  server_id      = azurerm_mssql_server.sql.id
  sku_name       = var.sql_db_sku_name
  zone_redundant = false

  tags = local.common_tags
}

# =========================================================
# Storage Account + Container
# =========================================================

resource "azurerm_storage_account" "st" {
  name                     = local.st_name
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false
  public_network_access_enabled   = true

  tags = local.common_tags
}

resource "azurerm_storage_container" "attachments" {
  name                  = local.attachment_container_name
  storage_account_id    = azurerm_storage_account.st.id
  container_access_type = "private"
}
# =========================================================
# Azure Container Registry
# =========================================================

resource "azurerm_container_registry" "acr" {
  name                = local.acr_name
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = var.acr_sku
  admin_enabled       = false

  tags = local.common_tags
}
# =========================================================
# App Service Plan
# =========================================================

resource "azurerm_service_plan" "asp" {
  name                = local.asp_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  os_type             = "Linux"
  sku_name            = var.app_service_plan_sku

  tags = local.common_tags
}

# =========================================================
# Linux Web App
# =========================================================

resource "azurerm_linux_web_app" "api" {
  name                = local.app_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  service_plan_id     = azurerm_service_plan.asp.id
  https_only          = true

  virtual_network_subnet_id = azurerm_subnet.app_integration.id

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on                         = true
    http2_enabled                     = true
    health_check_path                 = "/actuator/health"
    health_check_eviction_time_in_min = 2
    vnet_route_all_enabled            = true

    dynamic "application_stack" {
      for_each = var.use_container ? [] : [1]
      content {
        java_server         = "JAVA"
        java_server_version = "SE"
        java_version        = var.java_version
      }
    }

    dynamic "application_stack" {
      for_each = var.use_container ? [1] : []
      content {
        docker_image_name   = "${var.backend_image_name}:${var.backend_image_tag}"
        docker_registry_url = "https://${azurerm_container_registry.acr.login_server}"
      }
    }

    container_registry_use_managed_identity = var.use_container
  }

  app_settings = {
    WEBSITES_PORT = var.app_websites_port

    SPRING_PROFILES_ACTIVE     = var.environment
    SPRING_DATASOURCE_URL      = local.spring_datasource_url
    SPRING_DATASOURCE_USERNAME = var.sql_admin_username
    SPRING_DATASOURCE_PASSWORD = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault_secret.sql_admin_password.versionless_id})"

    APP_STORAGE_ACCOUNT_NAME   = azurerm_storage_account.st.name
    APP_STORAGE_CONTAINER_NAME = azurerm_storage_container.attachments.name

    APP_AI_ENABLED         = tostring(var.ai_enabled)
    APP_AI_TIMEOUT_MS      = tostring(var.ai_timeout_ms)
    APP_AI_ENDPOINT        = azurerm_cognitive_account.openai.endpoint
    APP_AI_DEPLOYMENT_NAME = azurerm_cognitive_deployment.incident_classifier.name
    APP_AI_API_KEY         = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault_secret.ai_api_key.versionless_id})"

    APP_JWT_SECRET = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault_secret.jwt_secret.versionless_id})"

    APPLICATIONINSIGHTS_CONNECTION_STRING = azurerm_application_insights.appi.connection_string
  }

  tags = local.common_tags

  depends_on = [
    azurerm_key_vault_secret.sql_admin_password,
    azurerm_key_vault_secret.jwt_secret,
    azurerm_key_vault_secret.ai_api_key
  ]
}

# =========================================================
# RBAC para la identidad del App Service
# =========================================================

resource "azurerm_role_assignment" "webapp_kv_secrets_user" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_linux_web_app.api.identity[0].principal_id
}

resource "azurerm_role_assignment" "webapp_blob_data_contributor" {
  scope                = azurerm_storage_account.st.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_linux_web_app.api.identity[0].principal_id
}

resource "azurerm_role_assignment" "webapp_acr_pull" {
  scope                = azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_linux_web_app.api.identity[0].principal_id
}

# =========================================================
# Private Endpoints
# =========================================================

resource "azurerm_private_endpoint" "sql" {
  name                = local.pe_sql_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  subnet_id           = azurerm_subnet.private_endpoints.id

  private_service_connection {
    name                           = "psc-sql-${local.name_base}"
    private_connection_resource_id = azurerm_mssql_server.sql.id
    is_manual_connection           = false
    subresource_names              = ["sqlServer"]
  }

  private_dns_zone_group {
    name                 = "pdzg-sql"
    private_dns_zone_ids = [azurerm_private_dns_zone.sql.id]
  }

  tags = local.common_tags
}

resource "azurerm_private_endpoint" "blob" {
  name                = local.pe_blob_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  subnet_id           = azurerm_subnet.private_endpoints.id

  private_service_connection {
    name                           = "psc-blob-${local.name_base}"
    private_connection_resource_id = azurerm_storage_account.st.id
    is_manual_connection           = false
    subresource_names              = ["blob"]
  }

  private_dns_zone_group {
    name                 = "pdzg-blob"
    private_dns_zone_ids = [azurerm_private_dns_zone.blob.id]
  }

  tags = local.common_tags
}

resource "azurerm_private_endpoint" "kv" {
  name                = local.pe_kv_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  subnet_id           = azurerm_subnet.private_endpoints.id

  private_service_connection {
    name                           = "psc-kv-${local.name_base}"
    private_connection_resource_id = azurerm_key_vault.kv.id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  private_dns_zone_group {
    name                 = "pdzg-kv"
    private_dns_zone_ids = [azurerm_private_dns_zone.kv.id]
  }

  tags = local.common_tags
}

# =========================================================
# IA
# =========================================================


resource "azurerm_cognitive_account" "openai" {
  name                = local.openai_name
  location            = var.ai_location
  resource_group_name = azurerm_resource_group.rg.name
  kind                = "OpenAI"
  sku_name            = "S0"

  custom_subdomain_name         = local.openai_name
  public_network_access_enabled = true

  tags = local.common_tags
}

resource "azurerm_cognitive_deployment" "incident_classifier" {
  name                 = var.ai_deployment_name
  cognitive_account_id = azurerm_cognitive_account.openai.id

  model {
    format  = "OpenAI"
    name    = var.ai_model_name
    version = var.ai_model_version
  }

  sku {
    name = "Standard"
  }
}

