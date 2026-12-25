locals {
  vnet = "labnet"
  cidr = "10.10.0.0/24"

  # Fixed addresses that don't belong to one VM. Use .2 to .99: VM IDs give .100 and up.
  api_ips = {
    platform = cidrhost(local.cidr, 10)
  }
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
