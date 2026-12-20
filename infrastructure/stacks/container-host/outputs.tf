output "container_host" {
  description = "Container host VM ID, name and MAC"
  value = {
    vm_id       = module.container_host.vm_id
    name        = module.container_host.name
    mac_address = module.container_host.mac_address
  }
}
