variable "name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "target_id" {
  type = string
}

variable "subresource" {
  type = string
}

variable "zone_id" {
  type = string
}

variable "tags" {
  type = map(string)
}
