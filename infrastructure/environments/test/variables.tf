variable "subscription_id" {
  type = string
}

variable "tenant_id" {
  type = string
}

variable "environment" {
  type = string
}

variable "project" {
  type = string
}

variable "owner" {
  type = string
}

variable "cost_center" {
  type = string
}

variable "location" {
  type = string
}

variable "region_code" {
  type = string
}

variable "vnet_cidr" {
  type = string
}

variable "node_cidr" {
  type = string
}

variable "private_cidr" {
  type = string
}

variable "storage_name" {
  type = string
}

variable "vault_name" {
  type = string
}

variable "acr_name" {
  type = string
}

variable "aks_sku_tier" {
  type = string
}

variable "node_vm_size" {
  type = string
}

variable "node_min_count" {
  type = number
}

variable "node_max_count" {
  type = number
}

variable "zones" {
  type = list(string)
}

variable "service_cidr" {
  type = string
}

variable "dns_service_ip" {
  type = string
}

variable "pod_cidr" {
  type = string
}

variable "log_retention_days" {
  type = number
}

variable "storage_cmk_key_id" {
  type = string
}
variable "storage_cmk_identity_id" {
  type = string
}

variable "disk_encryption_set_id" {
  type = string
}

variable "acr_replica_location" { type = string }
