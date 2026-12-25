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

output "dns_domain" {
  description = "Search domain, owned by the bootstrap stack (host DNS settings)"
  value       = data.proxmox_virtual_environment_dns.host.domain
}

output "dns_servers" {
  description = "DNS servers, owned by the bootstrap stack (host DNS settings)"
  value       = data.proxmox_virtual_environment_dns.host.servers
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

output "api_ips" {
  description = "Cluster name => address of its Kubernetes API"
  value       = local.api_ips
}
