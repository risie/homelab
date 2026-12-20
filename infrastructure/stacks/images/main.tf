resource "proxmox_download_file" "ubuntu_noble" {
  content_type       = "import"
  datastore_id       = "local"
  node_name          = "proxmox"
  url                = "https://cloud-images.ubuntu.com/noble/20261215/noble-server-cloudimg-amd64.img"
  file_name          = "noble-server-cloudimg-amd64-20261215.qcow2"
  checksum           = "8b30889c4dd7210ebb9a875fb57ea0a678064afcbeea2c73fc921352dacf8757"
  checksum_algorithm = "sha256"
}
