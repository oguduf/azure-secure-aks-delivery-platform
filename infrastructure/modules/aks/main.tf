resource "azurerm_kubernetes_cluster" "this" {
  name                      = var.name
  location                  = var.location
  resource_group_name       = var.resource_group_name
  dns_prefix                = var.name
  private_cluster_enabled   = true
  local_account_disabled    = true
  oidc_issuer_enabled       = true
  workload_identity_enabled = true
  sku_tier                  = var.sku_tier
  azure_policy_enabled      = true
  disk_encryption_set_id    = var.disk_encryption_set_id
  automatic_upgrade_channel = "stable"
  tags                      = var.tags
  default_node_pool {
    name                         = "system"
    max_pods                     = 50
    host_encryption_enabled      = true
    os_disk_type                 = "Ephemeral"
    os_disk_size_gb              = 30
    vm_size                      = var.vm_size
    vnet_subnet_id               = var.subnet_id
    auto_scaling_enabled         = true
    min_count                    = var.min_count
    max_count                    = var.max_count
    zones                        = var.zones
    only_critical_addons_enabled = true
  }
  identity {
    type         = "UserAssigned"
    identity_ids = [var.identity_id]
  }
  azure_active_directory_role_based_access_control {
    azure_rbac_enabled = true
    tenant_id          = var.tenant_id
  }
  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_data_plane  = "cilium"
    network_policy      = "cilium"
    service_cidr        = var.service_cidr
    dns_service_ip      = var.dns_service_ip
    pod_cidr            = var.pod_cidr
  }
  key_vault_secrets_provider { secret_rotation_enabled = true }
  oms_agent { log_analytics_workspace_id = var.workspace_id }
}
resource "azurerm_kubernetes_cluster_node_pool" "workload" {
  name                    = "workload"
  max_pods                = 50
  host_encryption_enabled = true
  kubernetes_cluster_id   = azurerm_kubernetes_cluster.this.id
  vm_size                 = var.vm_size
  vnet_subnet_id          = var.subnet_id
  auto_scaling_enabled    = true
  min_count               = var.min_count
  max_count               = var.max_count
  zones                   = var.zones
  tags                    = var.tags
}
resource "azurerm_role_assignment" "acr_pull" {
  scope                = var.acr_id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.this.kubelet_identity[0].object_id
}
