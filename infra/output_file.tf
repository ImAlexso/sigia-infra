resource "local_file" "outputs_md" {
  filename = "${path.module}/outputs.md"

  content = <<EOT
# Outputs Infra ${upper(var.project_name)}

## App Service
- Plan Name: ${module.app.app_service_plan_name}
- Web App Name: ${module.app.linux_web_app_name}
- URL: https://${module.app.default_hostname}

## SQL
- Server: ${module.data.sql_server_name}
- FQDN: ${module.data.sql_fully_qualified_domain_name}
- Database: ${module.data.sql_database_name}

## Storage
- Account: ${module.storage.storage_account_name}
- Container: ${module.storage.storage_container_name}

## Key Vault
- Name: ${module.security.key_vault_name}
- URI: ${module.security.key_vault_uri}

## ACR
- Name: ${module.acr.container_registry_name}
- Login Server: ${module.acr.login_server}

## Monitoring
- Application Insights: ${module.monitoring.application_insights_name}
- Log Analytics Workspace: ${module.monitoring.log_analytics_workspace_name}

## Network
- VNet: ${module.network.virtual_network_name}
- App Integration Subnet: ${module.network.app_integration_subnet_name}
- Private Endpoints Subnet: ${module.network.private_endpoints_subnet_name}

## Azure OpenAI
- Resource: ${module.ai.openai_account_name}
- Endpoint: ${module.ai.openai_endpoint}
- Deployment: ${module.ai.deployment_name}
- Model: ${var.ai_model_name}
- Version: ${var.ai_model_version}
EOT
}
