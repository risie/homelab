# VM settings follow the Talos guide for Proxmox: UEFI, q35, VirtIO SCSI (not "single"), no ballooning.
resource "proxmox_virtual_environment_vm" "node" {
  for_each = var.nodes

  name            = each.key
  node_name       = coalesce(each.value.host, var.proxmox.host)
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
    bridge   = var.proxmox.network.vnet
    model    = "virtio"
    firewall = true
  }

  efi_disk {
    datastore_id      = var.proxmox.vm_storage
    type              = "4m"
    pre_enrolled_keys = false
  }

  disk {
    datastore_id = var.proxmox.vm_storage
    import_from  = var.image.id
    interface    = "scsi0"
    discard      = "on"
    size         = 100
  }

  # Only the network: Talos has no users, and gets the rest of its config over its API.
  initialization {
    datastore_id = var.proxmox.vm_storage

    ip_config {
      ipv4 {
        address = "${local.node_ips[each.key]}/${split("/", var.proxmox.network.cidr)[1]}"
        gateway = var.proxmox.network.gateway
      }
    }

    dns {
      domain  = var.proxmox.network.dns_domain
      servers = var.proxmox.network.dns_servers
    }
  }

  lifecycle {
    # The image is only for the first boot. Upgrades go through the Talos API, never by replacing the VM.
    ignore_changes = [disk[0].import_from]
  }
}
