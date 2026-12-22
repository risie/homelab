# One Ubuntu cloud-image VM on the lab network. Everything that differs between VMs is a variable
# with a sensible default; everything that should be the same everywhere (virtio, iothread,
# cloud-init from built-in fields, lab networking) is fixed here.

# The live lab network (read from Proxmox) and this VM's address, derived from its VM ID.
module "network" {
  source    = "../lab-network"
  vm_id     = var.vm_id
  node_name = var.node_name
}

# The image is owned by stacks/images. Look it up in Proxmox (reality), never in another stack's
# state: the plan fails if it doesn't exist yet.
data "proxmox_file" "image" {
  node_name    = var.node_name
  datastore_id = "local"
  content_type = "import"
  file_name    = var.image_file
}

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
    bridge   = module.network.vnet
    model    = "virtio"
    firewall = var.nic_firewall
  }

  # OS disk, imported from the cloud image (always disk[0], see ignore_changes below)
  disk {
    datastore_id = var.datastore_id
    import_from  = data.proxmox_file.image.id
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
  # Static address on the lab network; the host routes and SNATs it out to the LAN.
  # DNS comes from the bootstrap stack's host settings, looked up by lab-network.
  initialization {
    user_account {
      username = var.username
      keys     = [trimspace(file(pathexpand(var.ssh_public_key_file)))]
    }
    ip_config {
      ipv4 {
        address = module.network.ipv4_address
        gateway = module.network.gateway
      }
    }
    dns {
      domain  = module.network.dns_domain
      servers = module.network.dns_servers
    }
  }

  lifecycle {
    # A newer image must not rebuild running VMs. New images apply to new VMs only.
    ignore_changes = [disk[0].import_from]
  }
}
