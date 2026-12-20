# Stack: base images. The single owner of every image file; VM stacks read the IDs from outputs.
# Lowest layer: nothing here depends on another stack.
#
# To update an image: add the new dated release next to the old one, point stacks at the new output,
# rebuild what should move, then remove the old one. Never edit a pinned URL/checksum in place.

resource "proxmox_download_file" "ubuntu_noble" {
  content_type       = "import"
  datastore_id       = "local"
  node_name          = var.proxmox_node
  url                = "https://cloud-images.ubuntu.com/noble/20261215/noble-server-cloudimg-amd64.img"
  file_name          = "noble-server-cloudimg-amd64-20261215.qcow2"
  checksum           = "8b30889c4dd7210ebb9a875fb57ea0a678064afcbeea2c73fc921352dacf8757"
  checksum_algorithm = "sha256"
}
