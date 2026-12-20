# Stack: the long-lived container host. Own state, so the throwaway k8s lab can never touch it.

data "local_file" "ssh_public_key" {
  filename = pathexpand("~/.ssh/homelab_ed25519.pub")
}

# The image is owned by the images stack. Read its ID from that stack's outputs (its contract).
# Apply the images stack first. When state moves to a remote backend, only backend/config change here.
data "terraform_remote_state" "images" {
  backend = "local"
  config = {
    path = "../images/terraform.tfstate"
  }
}

module "container_host" {
  source = "../../modules/vm"

  name      = "container-host"
  node_name = var.proxmox_node
  vm_id     = 100

  size         = "large"
  os_disk_gb   = 80
  data_disk_gb = 200

  image_id       = data.terraform_remote_state.images.outputs.ubuntu_noble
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
