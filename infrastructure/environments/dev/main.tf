locals {
  tags   = { Environment = var.environment, Project = var.project, Owner = var.owner, ManagedBy = "Terraform", CostCenter = var.cost_center }
  prefix = "${var.project}-${var.environment}-${var.region_code}"
}
module "resource_group" {
  source   = "../../modules/resource-group"
  name     = "rg-${local.prefix}"
  location = var.location
  tags     = local.tags
}
module "networking" {
  source              = "../../modules/networking"
  name                = "vnet-${local.prefix}"
  resource_group_name = module.resource_group.name
  location            = var.location
  vnet_cidr           = var.vnet_cidr
  node_cidr           = var.node_cidr
  private_cidr        = var.private_cidr
  tags                = local.tags
}
module "nsg" {
  source              = "../../modules/network-security"
  name                = "nsg-${local.prefix}"
  resource_group_name = module.resource_group.name
  location            = var.location
  subnet_id           = module.networking.node_subnet_id
  tags                = local.tags
}
module "storage" {
  source              = "../../modules/storage"
  name                = var.storage_name
  resource_group_name = module.resource_group.name
  location            = var.location
  tags                = local.tags
}
module "vault" {
  source              = "../../modules/key-vault"
  name                = var.vault_name
  resource_group_name = module.resource_group.name
  location            = var.location
  tenant_id           = var.tenant_id
  tags                = local.tags
}
module "dns" {
  for_each            = { blob = "privatelink.blob.core.windows.net", vault = "privatelink.vaultcore.azure.net" }
  source              = "../../modules/private-dns"
  zone_name           = each.value
  resource_group_name = module.resource_group.name
  vnet_id             = module.networking.id
  tags                = local.tags
}
module "endpoint" {
  for_each            = { blob = { id = module.storage.id, subresource = "blob" }, vault = { id = module.vault.id, subresource = "vault" } }
  source              = "../../modules/private-endpoint"
  name                = "pe-${each.key}-${local.prefix}"
  location            = var.location
  resource_group_name = module.resource_group.name
  subnet_id           = module.networking.private_subnet_id
  target_id           = each.value.id
  subresource         = each.value.subresource
  zone_id             = module.dns[each.key].id
  tags                = local.tags
}
module "acr" {
  source              = "../../modules/acr"
  name                = var.acr_name
  location            = var.location
  resource_group_name = module.resource_group.name
  tags                = local.tags
}
module "acr_dns" {
  source              = "../../modules/private-dns"
  zone_name           = "privatelink.azurecr.io"
  resource_group_name = module.resource_group.name
  vnet_id             = module.networking.id
  tags                = local.tags
}
module "acr_endpoint" {
  source              = "../../modules/private-endpoint"
  name                = "pe-acr-${local.prefix}"
  location            = var.location
  resource_group_name = module.resource_group.name
  subnet_id           = module.networking.private_subnet_id
  target_id           = module.acr.id
  subresource         = "registry"
  zone_id             = module.acr_dns.id
  tags                = local.tags
}
module "monitoring" {
  source              = "../../modules/monitoring"
  name                = "law-${local.prefix}"
  location            = var.location
  resource_group_name = module.resource_group.name
  retention_days      = var.log_retention_days
  tags                = local.tags
}
module "identity" {
  source              = "../../modules/identity"
  name                = "id-${local.prefix}"
  location            = var.location
  resource_group_name = module.resource_group.name
  tags                = local.tags
}
resource "azurerm_role_assignment" "aks_subnet" {
  scope                = module.networking.node_subnet_id
  role_definition_name = "Network Contributor"
  principal_id         = module.identity.principal_id
}
module "aks" {
  source              = "../../modules/aks"
  identity_id         = module.identity.id
  depends_on          = [azurerm_role_assignment.aks_subnet]
  name                = "aks-${local.prefix}"
  location            = var.location
  resource_group_name = module.resource_group.name
  tenant_id           = var.tenant_id
  sku_tier            = var.aks_sku_tier
  vm_size             = var.node_vm_size
  subnet_id           = module.networking.node_subnet_id
  min_count           = var.node_min_count
  max_count           = var.node_max_count
  zones               = var.zones
  service_cidr        = var.service_cidr
  dns_service_ip      = var.dns_service_ip
  pod_cidr            = var.pod_cidr
  workspace_id        = module.monitoring.id
  acr_id              = module.acr.id
  tags                = local.tags
}
resource "azurerm_monitor_diagnostic_setting" "vault" {
  name                       = "audit-to-log-analytics"
  target_resource_id         = module.vault.id
  log_analytics_workspace_id = module.monitoring.id
  enabled_log { category = "AuditEvent" }
  enabled_metric { category = "AllMetrics" }
}
