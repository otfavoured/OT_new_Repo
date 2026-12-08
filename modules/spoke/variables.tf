variable "vnet_name" {
  type        = string
  description = "Name of the spoke VNet"
}

variable "vnet_cidr" {
  type        = string
  description = "CIDR range of the spoke VNet"
}

variable "subnet_name" {
  type        = string
  description = "Name of the workload subnet"
}

variable "subnet_cidr" {
  type        = string
  description = "CIDR range of the workload subnet"
}

variable "location" {
  type        = string
  description = "Azure region"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group containing the spoke resources"
}