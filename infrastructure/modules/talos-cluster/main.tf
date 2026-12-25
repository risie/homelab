# Each node's address on the lab network, derived from its VM ID.
module "network" {
  source   = "../lab-network"
  for_each = var.nodes

  vm_id     = each.value.vm_id
  node_name = each.value.proxmox_node
}

# The image is owned by stacks/images and must exist on every Proxmox node that runs a Talos node.
data "proxmox_file" "image" {
  for_each = var.nodes

  node_name    = each.value.proxmox_node
  datastore_id = "local"
  content_type = "import"
  file_name    = var.image_file
}

# VM settings follow the Talos guide for Proxmox: UEFI, q35, VirtIO SCSI (not "single"), no ballooning.
resource "proxmox_virtual_environment_vm" "node" {
  for_each = var.nodes

  name            = each.key
  node_name       = each.value.proxmox_node
  vm_id           = each.value.vm_id
  machine         = "q35"
  bios            = "ovmf"
  scsi_hardware   = "virtio-scsi-pci"
  stop_on_destroy = true # there is no guest agent to ask for a clean shutdown

  operating_system {
    type = "l26"
  }

  cpu {
    cores = var.cores
    type  = "host"
  }

  memory {
    dedicated = var.memory_mb
  }

  network_device {
    bridge   = module.network[each.key].vnet
    model    = "virtio"
    firewall = true
  }

  efi_disk {
    datastore_id      = var.datastore_id
    type              = "4m"
    pre_enrolled_keys = false
  }

  disk {
    datastore_id = var.datastore_id
    import_from  = data.proxmox_file.image[each.key].id
    interface    = "scsi0"
    discard      = "on"
    size         = var.disk_gb
  }

  # Only the network: Talos has no users, and gets the rest of its config over its API.
  initialization {
    datastore_id = var.datastore_id

    ip_config {
      ipv4 {
        address = module.network[each.key].ipv4_address
        gateway = module.network[each.key].gateway
      }
    }

    dns {
      domain  = module.network[each.key].dns_domain
      servers = module.network[each.key].dns_servers
    }
  }

  lifecycle {
    # The image is only for the first boot. Upgrades go through the Talos API, never by replacing the VM.
    ignore_changes = [disk[0].import_from]
  }
}
