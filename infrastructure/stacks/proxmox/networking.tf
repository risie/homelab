resource "proxmox_sdn_zone_simple" "zone" {
  id   = module.proxmox.network.zone
  ipam = "pve"
}

resource "proxmox_sdn_vnet" "vnet" {
  id   = module.proxmox.network.vnet
  zone = proxmox_sdn_zone_simple.zone.id
}

resource "proxmox_sdn_subnet" "subnet" {
  cidr    = module.proxmox.network.cidr
  gateway = module.proxmox.network.gateway
  snat    = true
  vnet    = proxmox_sdn_vnet.vnet.id
}

# SDN changes are only "pending" until Proxmox applies them (Datacenter > SDN > Apply).
# This resource presses that button: it is replaced, and so re-runs the apply, whenever an SDN object changes.
resource "proxmox_sdn_applier" "apply" {
  lifecycle {
    replace_triggered_by = [
      proxmox_sdn_zone_simple.zone,
      proxmox_sdn_vnet.vnet,
      proxmox_sdn_subnet.subnet,
    ]
  }
}
