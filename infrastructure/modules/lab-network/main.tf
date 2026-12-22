locals {
  vnet = "labnet"
  cidr = "10.10.0.0/24"
}

data "proxmox_sdn_vnet" "lab" {
  id = local.vnet
}

data "proxmox_sdn_subnet" "lab" {
  vnet = data.proxmox_sdn_vnet.lab.id
  cidr = local.cidr
}

data "proxmox_virtual_environment_dns" "host" {
  node_name = var.node_name
}
