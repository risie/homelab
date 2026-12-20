output "container_host" {
  description = "Container host VM ID, name and IP"
  value = {
    vm_id        = module.container_host.vm_id
    name         = module.container_host.name
    ipv4_address = module.container_host.ipv4_address
  }
}
