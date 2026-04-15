# =========================================================
# Local values for naming, DNS zones and common tags
# =========================================================

locals {
  # Base naming block
  name_base = "p${var.project_code}-${var.environment}-${var.location_short}"

  # =========================================================
  # Core resources
  # =========================================================

  rg_name   = "rg-${local.name_base}"
  vnet_name = "vnet-${local.name_base}"

  # =========================================================
  # Subnets
  # =========================================================

  snet_app_name = "snet-${local.name_base}-app"
  snet_pe_name  = "snet-${local.name_base}-pe"

  # =========================================================
  # Monitoring
  # =========================================================

  law_name  = "law-${local.name_base}"
  appi_name = "appi-${local.name_base}"

  # =========================================================
  # App resources
  # =========================================================

  asp_name = "asp-${local.name_base}"

  # =========================================================
  # Data resources
  # =========================================================

  db_name = "sqldb-p${var.project_code}-${var.environment}"

  # =========================================================
  # Private Endpoints
  # =========================================================

  pe_sql_name    = "pe-sql-${local.name_base}"
  pe_blob_name   = "pe-blob-${local.name_base}"
  pe_kv_name     = "pe-kv-${local.name_base}"
  pe_acr_name    = "pe-acr-${local.name_base}"
  pe_openai_name = "pe-openai-${local.name_base}"

  # =========================================================
  # Private service connections
  # =========================================================

  psc_sql_name    = "psc-sql-${local.name_base}"
  psc_blob_name   = "psc-blob-${local.name_base}"
  psc_kv_name     = "psc-kv-${local.name_base}"
  psc_acr_name    = "psc-acr-${local.name_base}"
  psc_openai_name = "psc-openai-${local.name_base}"

  # =========================================================
  # Private DNS zone links
  # =========================================================

  dns_link_sql_name    = "link-sql-${local.name_base}"
  dns_link_blob_name   = "link-blob-${local.name_base}"
  dns_link_kv_name     = "link-kv-${local.name_base}"
  dns_link_acr_name    = "link-acr-${local.name_base}"
  dns_link_openai_name = "link-openai-${local.name_base}"

  # =========================================================
  # Private DNS zones
  # =========================================================

  pdns_sql_name    = "privatelink.database.windows.net"
  pdns_blob_name   = "privatelink.blob.core.windows.net"
  pdns_kv_name     = "privatelink.vaultcore.azure.net"
  pdns_acr_name    = "privatelink.azurecr.io"
  pdns_openai_name = "privatelink.openai.azure.com"

  # =========================================================
  # Globally unique / constrained names
  # =========================================================

  st_name     = substr(lower("stp${var.project_code}${var.environment}${var.location_short}"), 0, 24)
  kv_name     = substr(lower("kv-p${var.project_code}-${var.environment}-${var.location_short}"), 0, 24)
  sql_name    = substr(lower("sql-p${var.project_code}-${var.environment}-${var.location_short}"), 0, 63)
  app_name    = substr(lower("app-p${var.project_code}-${var.environment}-${var.location_short}"), 0, 60)
  acr_name    = substr(lower("acrp${var.project_code}${var.environment}${var.location_short}"), 0, 50)
  openai_name = substr(lower("oai-p${var.project_code}-${var.environment}-${var.location_short}"), 0, 60)

  # =========================================================
  # Common tags
  # =========================================================

  common_tags = {
    project     = var.project_code
    environment = var.environment
    managed_by  = "terraform"
  }
}
