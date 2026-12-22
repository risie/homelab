import {
  to = proxmox_virtual_environment_dns.host
  id = "proxmox"
}

resource "proxmox_virtual_environment_dns" "host" {
  node_name = "proxmox"
  domain    = "lab.internal"
  servers   = ["9.9.9.9", "1.1.1.1"]
}
