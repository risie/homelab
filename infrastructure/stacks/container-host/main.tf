# Stack: the long-lived container host. Own state, so the throwaway k8s lab can never touch it.

data "local_file" "ssh_public_key" {
  filename = pathexpand("~/.ssh/homelab_ed25519.pub")
}

# Pinned, verified cloud image. Lives in the stack, not the module, so VMs share one download.
resource "proxmox_download_file" "ubuntu_cloud_image" {
  content_type       = "import"
  datastore_id       = "local"
  node_name          = var.proxmox_node
  url                = "https://cloud-images.ubuntu.com/noble/20261215/noble-server-cloudimg-amd64.img"
  file_name          = "noble-server-cloudimg-amd64-20261215.qcow2"
  checksum           = "8b30889c4dd7210ebb9a875fb57ea0a678064afcbeea2c73fc921352dacf8757"
  checksum_algorithm = "sha256"
}

module "container_host" {
  source = "../../modules/vm"

  name      = "container-host"
  node_name = var.proxmox_node
  vm_id     = 100

  cores        = 4
  memory_mb    = 6144
  os_disk_gb   = 80
  data_disk_gb = 200

  image_id       = proxmox_download_file.ubuntu_cloud_image.id
  ssh_public_key = data.local_file.ssh_public_key.content

  # Pinned to the MAC it already has, so the router's DHCP reservation keeps working after a rebuild.
  mac_address = "BC:24:11:F4:19:17"

  # Kept as it is today. TODO: decide whether the VM should use the Proxmox firewall.
  nic_firewall = false

  # Set false to power it off and free 6 GB for the k8s lab. The VM and its disks are kept.
  started = true

  # Long-lived: Proxmox refuses to delete it until this is turned off.
  protection = true
}

# The VM used to live at the root of the old infrastructure/ folder. This tells Tofu it's the same
# VM under a new address, so it renames it in state instead of destroying and recreating it.
# Safe to delete after the first successful apply.
moved {
  from = proxmox_virtual_environment_vm.container_host
  to   = module.container_host.proxmox_virtual_environment_vm.vm
}
