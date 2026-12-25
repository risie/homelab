resource "proxmox_virtual_environment_dns" "host" {
  node_name = module.proxmox.host
  domain    = module.proxmox.network.dns_domain
  servers   = module.proxmox.network.dns_servers
}
