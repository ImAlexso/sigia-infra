# =========================================================
# Configuración general del entorno
# =========================================================

subscription_id = "8af0fa95-7507-4001-b7db-674f8821941c"

location       = "westeurope"
location_short = "we"
environment    = "dev"
project_name   = "incidencias"
name_suffix    = "alex"

# =========================================================
# Configuración de red
# =========================================================

vnet_cidr                     = "10.20.0.0/16"
app_integration_subnet_cidr   = "10.20.1.0/24"
private_endpoints_subnet_cidr = "10.20.2.0/24"

# =========================================================
# Configuración de Azure SQL
# =========================================================

sql_admin_username = "sqladmin"
sql_db_sku_name    = "Basic"

# =========================================================
# Configuración de Key Vault
# =========================================================
alex_object_id       = "5ab82ef7-56b6-4bf3-b6ab-686e1d21b7ca"
kv_sql_secret        = "sql-admin-password"
kv_jwt_secret        = "jwt-secret"
kv_ai_api_key_secret = "ai-api-key"

# =========================================================
# Configuración de Storage
# =========================================================

attachment_container_name = "incident-attachments"

# =========================================================
# Configuración de App Service
# =========================================================

app_service_plan_sku = "B1"
app_websites_port    = "8080"
java_version         = "21"

# =========================================================
# Configuración de IA
# =========================================================

ai_enabled         = true
ai_timeout_ms      = 4000
ai_location        = "westeurope"
ai_model_name      = "gpt-4.1-mini"
ai_model_version   = "2025-04-14"
ai_deployment_name = "incident-classifier"

# =========================================================
# Configuración de Azure Container Registry
# =========================================================

acr_sku = "Basic"
#tras fase dos, cambio a true
use_container      = false
backend_image_name = "incidencias-backend"
backend_image_tag  = "dev"
