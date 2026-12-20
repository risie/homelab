# The contract other stacks rely on. Rename or remove an output only together with its consumers.

output "ubuntu_noble" {
  description = "Proxmox file ID of the pinned Ubuntu 24.04 cloud image, for import_from"
  value       = proxmox_download_file.ubuntu_noble.id
}
