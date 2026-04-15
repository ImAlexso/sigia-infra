# =========================================================
# Outputs útiles del despliegue
# =========================================================

output "resource_group_name" {
  description = "Nombre del Resource Group principal del proyecto."
  value       = azurerm_resource_group.rg.name
}

output "virtual_network_name" {
  description = "Nombre de la VNet principal."
  value       = azurerm_virtual_network.vnet.name
}

output "app_service_name" {
  description = "Nombre de la Linux Web App donde se desplegará la API."
  value       = azurerm_linux_web_app.api.name
}

output "app_service_default_hostname" {
  description = "Hostname por defecto de la Web App."
  value       = azurerm_linux_web_app.api.default_hostname
}

output "service_plan_name" {
  description = "Nombre del App Service Plan."
  value       = azurerm_service_plan.asp.name
}

output "sql_server_name" {
  description = "Nombre del servidor Azure SQL."
  value       = azurerm_mssql_server.sql.name
}

output "sql_server_fqdn" {
  description = "FQDN del servidor Azure SQL."
  value       = azurerm_mssql_server.sql.fully_qualified_domain_name
}

output "sql_database_name" {
  description = "Nombre de la base de datos Azure SQL."
  value       = azurerm_mssql_database.db.name
}

output "storage_account_name" {
  description = "Nombre del Storage Account principal."
  value       = azurerm_storage_account.st.name
}

output "attachments_container_name" {
  description = "Nombre del container de adjuntos."
  value       = azurerm_storage_container.attachments.name
}

output "key_vault_name" {
  description = "Nombre del Key Vault principal."
  value       = azurerm_key_vault.kv.name
}

output "log_analytics_workspace_name" {
  description = "Nombre del Log Analytics Workspace."
  value       = azurerm_log_analytics_workspace.law.name
}

output "application_insights_name" {
  description = "Nombre de Application Insights."
  value       = azurerm_application_insights.appi.name
}

# =========================================================
# Outputs Azure OpenAI
# =========================================================

output "openai_resource_name" {
  description = "Nombre del recurso Azure OpenAI."
  value       = azurerm_cognitive_account.openai.name
}

output "openai_endpoint" {
  description = "Endpoint del recurso Azure OpenAI."
  value       = azurerm_cognitive_account.openai.endpoint
}

output "openai_deployment_name" {
  description = "Nombre del deployment de Azure OpenAI."
  value       = azurerm_cognitive_deployment.incident_classifier.name
}

output "openai_summary" {
  description = "Resumen de configuración de Azure OpenAI."
  value = {
    resource_name   = azurerm_cognitive_account.openai.name
    endpoint        = azurerm_cognitive_account.openai.endpoint
    deployment_name = azurerm_cognitive_deployment.incident_classifier.name
    model_name      = var.ai_model_name
    model_version   = var.ai_model_version
    location        = azurerm_cognitive_account.openai.location
  }
}

# =========================================================
# Outputs ACR
# =========================================================

output "acr_name" {
  description = "Nombre del Azure Container Registry"
  value       = azurerm_container_registry.acr.name
}

output "acr_login_server" {
  description = "Login server del Azure Container Registry"
  value       = azurerm_container_registry.acr.login_server
}
