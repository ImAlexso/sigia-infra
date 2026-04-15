# =========================================================
# Outputs del bootstrap
# =========================================================

output "resource_group_name" {
  description = "Nombre del Resource Group donde se almacena el estado remoto."
  value       = azurerm_resource_group.tfstate.name
}

output "storage_account_name" {
  description = "Nombre del Storage Account que almacena el estado remoto."
  value       = azurerm_storage_account.tfstate.name
}

output "container_name" {
  description = "Nombre del container privado donde se guarda el tfstate."
  value       = azurerm_storage_container.tfstate.name
}