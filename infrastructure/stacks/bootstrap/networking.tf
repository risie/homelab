resource "proxmox_sdn_zone_simple" "zone" {
  id   = "lab"
  ipam = "pve"
}

resource "proxmox_sdn_vnet" "vnet" {
  id   = "labnet"
  zone = proxmox_sdn_zone_simple.zone.id
}

resource "proxmox_sdn_subnet" "subnet" {
  cidr    = "10.10.0.0/24"
  gateway = "10.10.0.1"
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
