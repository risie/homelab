locals {
  # The Image Factory build, identified by its content. This one is plain Talos without extensions.
  schematic = "376567988ad370138ad8b2698212367b8edcb69b5fd68c80be1f2ec7d603b4ba"
}

# The Secure Boot variant: signed, and it puts its own keys in the VM's firmware on the first boot.
resource "proxmox_download_file" "this" {
  content_type       = "import"
  datastore_id       = var.proxmox.image_storage
  node_name          = var.proxmox.host
  url                = "https://factory.talos.dev/image/${local.schematic}/${var.talos_version}/nocloud-amd64-secureboot.qcow2"
  file_name          = "talos-${var.talos_version}-nocloud-amd64-secureboot.qcow2"
  checksum           = var.sha256
  checksum_algorithm = "sha256"
}
