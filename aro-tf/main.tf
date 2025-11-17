terraform {
  required_version = ">= 1.3.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# --------------------------
# Resource Group
# --------------------------
resource "azurerm_resource_group" "aro" {
  name     = var.resource_group_name
  location = var.location
}

# --------------------------
# Virtual Network
# --------------------------
resource "azurerm_virtual_network" "aro_vnet" {
  name                = "aro-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.aro.location
  resource_group_name = azurerm_resource_group.aro.name
}

# --------------------------
# Subnets (Master & Worker)
# --------------------------
resource "azurerm_subnet" "master" {
  name                 = "master-subnet"
  resource_group_name  = azurerm_resource_group.aro.name
  virtual_network_name = azurerm_virtual_network.aro_vnet.name
  address_prefixes     = ["10.0.1.0/24"]

  private_link_service_network_policies_enabled = false
}

resource "azurerm_subnet" "worker" {
  name                 = "worker-subnet"
  resource_group_name  = azurerm_resource_group.aro.name
  virtual_network_name = azurerm_virtual_network.aro_vnet.name
  address_prefixes     = ["10.0.2.0/24"]

  private_link_service_network_policies_enabled = false
}

# --------------------------
# ARO Cluster
# --------------------------
resource "azurerm_redhat_openshift_cluster" "aro" {
  name                = var.cluster_name
  location            = azurerm_resource_group.aro.location
  resource_group_name = azurerm_resource_group.aro.name

  cluster_profile {
    domain               = var.domain
    resource_group_id    = azurerm_resource_group.aro.id
    version              = var.openshift_version
    pull_secret          = var.pull_secret
  }

  network_profile {
    pod_cidr    = "10.244.0.0/16"
    service_cidr = "172.30.0.0/16"
  }

  master_profile {
    vm_size      = "Standard_D8s_v3"
    subnet_id    = azurerm_subnet.master.id
    encryption_at_host_enabled = true
  }

  worker_profile {
    vm_size              = "Standard_D4s_v3"
    subnet_id            = azurerm_subnet.worker.id
    count                = var.worker_count
    disk_encryption_set_id = null
  }

  apiserver_profile {
    visibility = "Public"
  }

  ingress_profile {
    visibility = "Public"
  }

  depends_on = [
    azurerm_subnet.master,
    azurerm_subnet.worker
  ]
}
