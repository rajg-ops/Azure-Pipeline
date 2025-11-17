variable "resource_group_name" {
  type = string
}

variable "location" {
  type    = string
  default = "eastus"
}

variable "cluster_name" {
  type = string
}

variable "domain" {
  description = "Base DNS domain for the ARO cluster"
  type = string
}

variable "openshift_version" {
  type    = string
  default = "4.14.14"
}

variable "pull_secret" {
  description = "Red Hat pull secret JSON"
  type        = string
  sensitive   = true
}

variable "worker_count" {
  type    = number
  default = 3
}
