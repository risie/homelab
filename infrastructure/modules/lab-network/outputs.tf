output "zone" {
  description = "SDN zone ID"
  value       = data.proxmox_sdn_vnet.lab.zone
}

output "vnet" {
  description = "SDN VNet ID, also the bridge name VMs attach to"
  value       = data.proxmox_sdn_vnet.lab.id
}

output "cidr" {
  description = "Lab subnet"
  value       = data.proxmox_sdn_subnet.lab.cidr
}

output "gateway" {
  description = "The Proxmox host's address on the VNet"
  value       = data.proxmox_sdn_subnet.lab.gateway
}

# A VM's address is derived from its Proxmox VM ID: VM 201 => 10.10.0.201/24.
# VM IDs are unique in Proxmox, so two VMs can never get the same address.
output "ipv4_address" {
  description = "Address with prefix for var.vm_id, e.g. 10.10.0.201/24 (null without vm_id)"
  value       = var.vm_id == null ? null : "${cidrhost(local.cidr, var.vm_id)}/${split("/", local.cidr)[1]}"

  precondition {
    condition     = var.vm_id == null || can(cidrhost(local.cidr, var.vm_id))
    error_message = "This VM ID doesn't fit in the lab subnet (${local.cidr}). Use a VM ID from 100 to 254."
  }
}
