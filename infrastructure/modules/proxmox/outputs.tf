output "host" {
  description = "Proxmox host that things run on unless they say otherwise"
  value       = "proxmox"
}

output "image_storage" {
  description = "Storage for downloaded images"
  value       = "local"
}

output "vm_storage" {
  description = "Storage for VM disks"
  value       = "local-lvm"
}

output "network" {
  description = "The private network every VM is on"
  value       = local.network
}

output "api_ips" {
  description = "Cluster name => address of its Kubernetes API"
  value       = local.api_ips
}
