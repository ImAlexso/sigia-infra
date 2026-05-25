# =========================================================
# General environment configuration
# =========================================================

subscription_id = "8fbe6132-9821-4813-9ae2-9ff287770700"

project_name   = "sigia"
location       = "swedencentral"
location_short = "swc"
environment    = "pre"

# =========================================================
# Network configuration
# =========================================================

# VNet: 10.128.4.0/24 → entorno PRE separado de DEV

vnet_cidr = "10.128.4.0/24"

# Subnet App Integration
app_integration_subnet_cidr = "10.128.4.0/27"

# Subnet Private Endpoints
private_endpoints_subnet_cidr = "10.128.4.32/27"

# Espacio libre:
# 10.128.4.64 - 10.128.4.255

# =========================================================
# Azure SQL configuration
# =========================================================

sql_admin_username = "sqladmin"
sql_db_sku_name    = "Basic"

# =========================================================
# Key Vault configuration
# =========================================================

kv_sql_secret_name                    = "sql-admin-password"
kv_jwt_secret_name                    = "jwt-secret"
kv_ai_api_key_secret_name             = "ai-api-key"
kv_blob_connection_string_secret_name = "blob-connection-string"

# =========================================================
# Storage configuration
# =========================================================

attachment_container_name = "attachments"

# =========================================================
# App Service configuration
# =========================================================

app_service_plan_sku = "B1"
app_websites_port    = "8080"

container_image_name = "backend"
container_image_tag  = "pre"

# =========================================================
# Azure OpenAI configuration
# =========================================================

ai_enabled         = true
ai_timeout_ms      = 4000
ai_location        = "swedencentral"
ai_model_name      = "gpt-4o-mini"
ai_model_version   = "2024-07-18"
ai_deployment_name = "incident-classifier"

# =========================================================
# Azure Container Registry configuration
# =========================================================

acr_sku = "Basic"
