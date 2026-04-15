# =========================================================
# App
# =========================================================

output "app_service_plan_name" {
  description = "Name of the App Service Plan."
  value       = module.app.app_service_plan_name
}

output "linux_web_app_name" {
  description = "Name of the Linux Web App."
  value       = module.app.linux_web_app_name
}

output "linux_web_app_default_hostname" {
  description = "Default hostname of the Linux Web App."
  value       = module.app.default_hostname
}

# =========================================================
# SQL
# =========================================================

output "sql_server_name" {
  description = "Name of the Azure SQL Server."
  value       = module.data.sql_server_name
}

output "sql_server_fqdn" {
  description = "Fully qualified domain name of the Azure SQL Server."
  value       = module.data.sql_fully_qualified_domain_name
}

output "sql_database_name" {
  description = "Name of the Azure SQL Database."
  value       = module.data.sql_database_name
}

# =========================================================
# Storage
# =========================================================

output "storage_account_name" {
  description = "Name of the Storage Account."
  value       = module.storage.storage_account_name
}

output "storage_container_name" {
  description = "Name of the attachments storage container."
  value       = module.storage.storage_container_name
}

# =========================================================
# Key Vault
# =========================================================

output "key_vault_name" {
  description = "Name of the Key Vault."
  value       = module.security.key_vault_name
}

output "key_vault_uri" {
  description = "URI of the Key Vault."
  value       = module.security.key_vault_uri
}

# =========================================================
# ACR
# =========================================================

output "container_registry_name" {
  description = "Name of the Azure Container Registry."
  value       = module.acr.container_registry_name
}

output "container_registry_login_server" {
  description = "Login server of the Azure Container Registry."
  value       = module.acr.login_server
}

# =========================================================
# Monitoring
# =========================================================

output "application_insights_name" {
  description = "Name of the Application Insights instance."
  value       = module.monitoring.application_insights_name
}

output "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace."
  value       = module.monitoring.log_analytics_workspace_name
}

# =========================================================
# Network
# =========================================================

output "virtual_network_name" {
  description = "Name of the Virtual Network."
  value       = module.network.virtual_network_name
}

output "app_integration_subnet_name" {
  description = "Name of the App Service integration subnet."
  value       = module.network.app_integration_subnet_name
}

output "private_endpoints_subnet_name" {
  description = "Name of the private endpoints subnet."
  value       = module.network.private_endpoints_subnet_name
}

# =========================================================
# Azure OpenAI
# =========================================================

output "openai_account_name" {
  description = "Name of the Azure OpenAI account."
  value       = module.ai.openai_account_name
}

output "openai_endpoint" {
  description = "Endpoint of the Azure OpenAI account."
  value       = module.ai.openai_endpoint
}

output "openai_deployment_name" {
  description = "Name of the Azure OpenAI deployment."
  value       = module.ai.deployment_name
}

# =========================================================
# Sensitive / useful IDs
# =========================================================

output "linux_web_app_principal_id" {
  description = "Principal ID of the Linux Web App managed identity."
  value       = module.app.principal_id
}

output "application_insights_connection_string" {
  description = "Application Insights connection string."
  value       = module.monitoring.application_insights_connection_string
  sensitive   = true
}
