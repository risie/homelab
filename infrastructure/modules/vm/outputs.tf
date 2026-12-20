output "vm_id" {
  description = "Proxmox VM ID"
  value       = proxmox_virtual_environment_vm.vm.vm_id
}

output "name" {
  description = "VM name"
  value       = proxmox_virtual_environment_vm.vm.name
}

output "ipv4_address" {
  description = "Static IPv4 address with prefix, derived from the VM ID"
  value       = module.network.ipv4_address
}
