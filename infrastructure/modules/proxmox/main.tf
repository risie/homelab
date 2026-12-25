# Facts about our Proxmox, written once. It creates nothing: stacks/proxmox makes them real, other code uses them.
locals {
  network = {
    zone        = "lab"
    vnet        = "labnet"
    cidr        = "10.10.0.0/24"
    gateway     = "10.10.0.1"
    dns_domain  = "lab.internal"
    dns_servers = ["9.9.9.9", "1.1.1.1"]
  }

  # Cluster name => Kubernetes API address. Use .2 to .99: VM IDs give .100 and up.
  api_ips = {
    platform = "10.10.0.10"
  }
}
