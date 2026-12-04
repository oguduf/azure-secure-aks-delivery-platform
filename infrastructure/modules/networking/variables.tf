variable "name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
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

variable "tags" {
  type = map(string)
}
