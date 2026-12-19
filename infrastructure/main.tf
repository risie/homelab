data "local_file" "ssh_public_key" {
  filename = pathexpand("~/.ssh/homelab_ed25519.pub")
}

resource "proxmox_download_file" "ubuntu_cloud_image" {
  content_type       = "import"
  datastore_id       = "local"
  node_name          = var.proxmox_node
  url                = "https://cloud-images.ubuntu.com/noble/20261215/noble-server-cloudimg-amd64.img"
  file_name          = "noble-server-cloudimg-amd64-20261215.qcow2"
  checksum           = "8b30889c4dd7210ebb9a875fb57ea0a678064afcbeea2c73fc921352dacf8757"
  checksum_algorithm = "sha256"
}

resource "proxmox_virtual_environment_vm" "container_host" {
  name      = "container-host"
  node_name = var.proxmox_node

  cpu {
    cores = 4
    type  = "host"
  }

  memory {
    dedicated = 6144
  }

  network_device {
    bridge   = "vmbr0"
    model    = "virtio"
    firewall = false
  }

  disk {
    datastore_id = "local-lvm"
    import_from  = proxmox_download_file.ubuntu_cloud_image.id
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = 80
  }

  disk {
    datastore_id = "local-lvm"
    interface    = "virtio1"
    size         = 200
  }

  # The stock Ubuntu cloud image has no qemu-guest-agent. The current VM got it from the old
  # snippet; a fresh VM won't until the golden image. Set enabled = false if rebuilding before then.
  agent {
    enabled = false
    timeout = "60s"
  }

  # Cloud-init from Proxmox's built-in fields only: no snippet, so no SSH from Tofu to the host.
  # Anything beyond user, key and network (packages, commands) belongs in the image.
  initialization {
    user_account {
      username = "ubuntu"
      keys     = [trimspace(data.local_file.ssh_public_key.content)]
    }
    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
  }

  lifecycle {
    ignore_changes = [
      disk[0].import_from,
    ]
    # prevent_destroy = true
  }

}
