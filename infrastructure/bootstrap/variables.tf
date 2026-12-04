variable "subscription_id" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "storage_account_name" { type = string }
variable "state_principal_id" { type = string }
variable "storage_cmk_key_id" {
  type = string
}
variable "storage_cmk_identity_id" {
  type = string
}

variable "state_vnet_id" { type = string }
variable "state_private_endpoint_subnet_id" { type = string }
variable "diagnostics_workspace_id" { type = string }
