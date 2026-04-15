resource "local_file" "outputs_md" {
  filename = "${path.module}/outputs.md"

  content = <<EOT
# Outputs Infra Incidencias

## App Service
- Name: ${azurerm_linux_web_app.api.name}
- URL: https://${azurerm_linux_web_app.api.default_hostname}

## SQL
- Server: ${azurerm_mssql_server.sql.name}
- FQDN: ${azurerm_mssql_server.sql.fully_qualified_domain_name}
- DB: ${azurerm_mssql_database.db.name}

## Storage
- Account: ${azurerm_storage_account.st.name}
- Container: ${azurerm_storage_container.attachments.name}

## Key Vault
- Name: ${azurerm_key_vault.kv.name}

## ACR
- Name: ${azurerm_container_registry.acr.name}
- Login Server: ${azurerm_container_registry.acr.login_server}

## Monitoring
- App Insights: ${azurerm_application_insights.appi.name}
- Log Analytics: ${azurerm_log_analytics_workspace.law.name}

## Network
- VNet: ${azurerm_virtual_network.vnet.name}

## Azure OpenAI
- Resource: ${azurerm_cognitive_account.openai.name}
- Endpoint: ${azurerm_cognitive_account.openai.endpoint}
- Deployment: ${azurerm_cognitive_deployment.incident_classifier.name}
- Model: ${var.ai_model_name}
- Version: ${var.ai_model_version}
EOT
}
