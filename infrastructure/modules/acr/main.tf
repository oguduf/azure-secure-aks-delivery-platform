resource "azurerm_container_registry" "this" {
  #checkov:skip=CKV_AZURE_164:Azure no longer enables Docker Content Trust for new registries; deployment verifies signatures with cosign. See security/security-baseline.md.
  name                          = var.name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  sku                           = "Premium"
  admin_enabled                 = false
  quarantine_policy_enabled     = true
  public_network_access_enabled = false
  zone_redundancy_enabled       = true
  data_endpoint_enabled         = true
  retention_policy_in_days      = 30
  georeplications {
    location                = var.replica_location
    zone_redundancy_enabled = true
    tags                    = var.tags
  }
  tags = var.tags
}
