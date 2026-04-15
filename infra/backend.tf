terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate-incidencias-dev-we"
    storage_account_name = "stdevalexwe"
    container_name       = "tfstate"
    key                  = ""
  }
}
