provider "azurerm" {
  features {}
  subscription_id     = var.subscription_id
  storage_use_azuread = true
}
resource "azurerm_resource_group" "state" {
  name     = var.resource_group_name
  location = var.location
}
resource "azurerm_storage_account" "state" {
  #checkov:skip=CKV_AZURE_33:Azure Monitor queue read/write/delete diagnostics replace legacy queue logging; see security/security-baseline.md.
  name                            = var.storage_account_name
  resource_group_name             = azurerm_resource_group.state.name
  location                        = var.location
  account_tier                    = "Standard"
  account_replication_type        = "GZRS"
  min_tls_version                 = "TLS1_2"
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false
  public_network_access_enabled   = false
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
}
resource "azurerm_storage_container" "state" {
  #checkov:skip=CKV2_AZURE_21:Azure Monitor blob read/write/delete diagnostics replace legacy Storage Insights; see security/security-baseline.md.
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"
  depends_on            = [azurerm_private_endpoint.state, azurerm_private_dns_zone_virtual_network_link.state]
}
resource "azurerm_role_assignment" "state_writer" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = var.state_principal_id
}

resource "azurerm_private_dns_zone" "state" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = azurerm_resource_group.state.name
}
resource "azurerm_private_dns_zone_virtual_network_link" "state" {
  name                  = "state-vnet-link"
  resource_group_name   = azurerm_resource_group.state.name
  private_dns_zone_name = azurerm_private_dns_zone.state.name
  virtual_network_id    = var.state_vnet_id
}
resource "azurerm_private_endpoint" "state" {
  name                = "pe-terraform-state"
  resource_group_name = azurerm_resource_group.state.name
  location            = var.location
  subnet_id           = var.state_private_endpoint_subnet_id
  private_service_connection {
    name                           = "state-blob"
    private_connection_resource_id = azurerm_storage_account.state.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }
  private_dns_zone_group {
    name                 = "state-blob"
    private_dns_zone_ids = [azurerm_private_dns_zone.state.id]
  }
}
resource "azurerm_monitor_diagnostic_setting" "state_blob" {
  name                       = "state-blob-diagnostics"
  target_resource_id         = "${azurerm_storage_account.state.id}/blobServices/default"
  log_analytics_workspace_id = var.diagnostics_workspace_id
  enabled_log { category = "StorageRead" }
  enabled_log { category = "StorageWrite" }
  enabled_log { category = "StorageDelete" }
  enabled_metric { category = "Transaction" }
}
resource "azurerm_monitor_diagnostic_setting" "state_queue" {
  name                       = "state-queue-diagnostics"
  target_resource_id         = "${azurerm_storage_account.state.id}/queueServices/default"
  log_analytics_workspace_id = var.diagnostics_workspace_id
  enabled_log { category = "StorageRead" }
  enabled_log { category = "StorageWrite" }
  enabled_log { category = "StorageDelete" }
  enabled_metric { category = "Transaction" }
}