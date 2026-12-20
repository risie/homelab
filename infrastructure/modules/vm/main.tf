# One Ubuntu cloud-image VM. Everything that differs between VMs is a variable;
# everything that should be the same everywhere (virtio, iothread, cloud-init from built-in fields) is fixed here.

resource "proxmox_virtual_environment_vm" "vm" {
  name       = var.name
  node_name  = var.node_name
  vm_id      = var.vm_id
  started    = var.started
  on_boot    = var.on_boot
  protection = var.protection

  cpu {
    cores = local.size.cores
    type  = "host"
  }

  memory {
    dedicated = local.size.memory_mb
  }

  network_device {
    bridge      = var.bridge
    model       = "virtio"
    mac_address = var.mac_address
    firewall    = var.nic_firewall
  }

  # OS disk, imported from the cloud image (always disk[0], see ignore_changes below)
  disk {
    datastore_id = var.datastore_id
    import_from  = var.image_id
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = var.os_disk_gb
  }

  # Optional data disk: the block only exists when data_disk_gb > 0
  dynamic "disk" {
    for_each = var.data_disk_gb > 0 ? [var.data_disk_gb] : []
    content {
      datastore_id = var.datastore_id
      interface    = "virtio1"
      size         = disk.value
    }
  }

  agent {
    enabled = var.agent_enabled
    timeout = "60s"
  }

  # Cloud-init from Proxmox's built-in fields only: no snippet, so no SSH from Tofu to the host.
  # Anything beyond user, key and network (packages, commands) belongs in the image.
  initialization {
    user_account {
      username = var.username
      keys     = [trimspace(var.ssh_public_key)]
    }
    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
  }

  lifecycle {
    # A newer image must not rebuild running VMs. New images apply to new VMs only.
    ignore_changes = [disk[0].import_from]
  }
}
