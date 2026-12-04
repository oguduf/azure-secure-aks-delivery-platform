resource "azurerm_storage_account" "this" {
  #checkov:skip=CKV_AZURE_33:Azure Monitor queue read/write/delete diagnostics are created by each environment; see security/security-baseline.md.
  name                            = var.name
  resource_group_name             = var.resource_group_name
  location                        = var.location
  account_tier                    = "Standard"
  account_replication_type        = "GZRS"
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false
  identity {
    type         = "UserAssigned"
    identity_ids = [var.storage_cmk_identity_id]
  }
  customer_managed_key {
    key_vault_key_id          = var.storage_cmk_key_id
    user_assigned_identity_id = var.storage_cmk_identity_id
  }
  blob_properties {
    versioning_enabled = true
    delete_retention_policy { days = 30 }
    container_delete_retention_policy { days = 30 }
  }
  tags = var.tags
}

resource "azurerm_private_endpoint" "service" {
  name                = var.private_endpoint_name
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id
  tags                = var.tags
  private_service_connection {
    name                           = "private-service"
    private_connection_resource_id = azurerm_storage_account.this.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }
  private_dns_zone_group {
    name                 = "private-zone"
    private_dns_zone_ids = [var.private_dns_zone_id]
  }
}