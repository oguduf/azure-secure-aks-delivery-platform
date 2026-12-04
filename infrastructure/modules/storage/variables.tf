variable "name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "storage_cmk_key_id" {
  type = string
}
variable "storage_cmk_identity_id" {
  type = string
}

variable "private_endpoint_name" { type = string }
variable "private_endpoint_subnet_id" { type = string }
variable "private_dns_zone_id" { type = string }
