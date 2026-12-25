locals {
  datastore_id = "local-lvm"
}

# Each node's address on the lab network, derived from its VM ID.
module "network" {
  source   = "../lab-network"
  for_each = var.nodes

  vm_id     = each.value.vm_id
  node_name = each.value.proxmox_node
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
    cores = 4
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
    datastore_id      = local.datastore_id
    type              = "4m"
    pre_enrolled_keys = false
  }

  disk {
    datastore_id = local.datastore_id
    import_from  = var.image.id
    interface    = "scsi0"
    discard      = "on"
    size         = 100
  }

  # Only the network: Talos has no users, and gets the rest of its config over its API.
  initialization {
    datastore_id = local.datastore_id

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
