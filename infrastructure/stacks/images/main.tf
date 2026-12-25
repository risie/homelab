resource "proxmox_download_file" "ubuntu_noble" {
  content_type       = "import"
  datastore_id       = "local"
  node_name          = "proxmox"
  url                = "https://cloud-images.ubuntu.com/noble/20261215/noble-server-cloudimg-amd64.img"
  file_name          = "noble-server-cloudimg-amd64-20261215.qcow2"
  checksum           = "8b30889c4dd7210ebb9a875fb57ea0a678064afcbeea2c73fc921352dacf8757"
  checksum_algorithm = "sha256"
}

resource "proxmox_download_file" "talos" {
  content_type       = "import"
  datastore_id       = "local"
  node_name          = "proxmox"
  url                = "https://factory.talos.dev/image/376567988ad370138ad8b2698212367b8edcb69b5fd68c80be1f2ec7d603b4ba/v1.14.9/nocloud-amd64.qcow2"
  file_name          = "talos-v1.14.9-nocloud-amd64.qcow2"
  checksum           = "253c1eca4f03ebda436a7356a21e7c2fedd1f77d107109a8f7b9ad2e0a688588"
  checksum_algorithm = "sha256"
}
