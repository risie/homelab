output "id" {
  description = "Proxmox file ID of the disk image, for a node's first boot"
  value       = proxmox_download_file.this.id
}

output "installer" {
  description = "Installer for the same Talos build, used to upgrade running nodes"
  value       = "factory.talos.dev/nocloud-installer-secureboot/${local.schematic}:${var.talos_version}"
}
