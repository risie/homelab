# Stack: the long-lived container host. Own state, so the throwaway k8s lab can never touch it.

data "local_file" "ssh_public_key" {
  filename = pathexpand("~/.ssh/homelab_ed25519.pub")
}

# The image is owned by the images stack. Look it up in Proxmox itself (reality), not in that
# stack's state file: no access to another stack's state, and no coupling to where it is stored.
# Fails at plan time if the file doesn't exist, so apply the images stack first.
data "proxmox_file" "ubuntu_noble" {
  node_name    = var.proxmox_node
  datastore_id = "local"
  content_type = "import"
  file_name    = "noble-server-cloudimg-amd64-20261215.qcow2"
}

module "container_host" {
  source = "../../modules/vm"

  name      = "container-host"
  node_name = var.proxmox_node
  vm_id     = 100

  size         = "large"
  os_disk_gb   = 80
  data_disk_gb = 200

  image_id       = data.proxmox_file.ubuntu_noble.id
  ssh_public_key = data.local_file.ssh_public_key.content

  # Pinned to the MAC it already has, so the router's DHCP reservation keeps working after a rebuild.
  mac_address = "BC:24:11:F4:19:17"

  # Kept as it is today. TODO: decide whether the VM should use the Proxmox firewall.
  nic_firewall = false

  # Set false to power it off and free 6 GB for the k8s lab. The VM and its disks are kept.
  started = false

  # Long-lived: Proxmox refuses to delete it until this is turned off.
  protection = true
}
