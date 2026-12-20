output "nodes" {
  description = "Node name => VM ID and IP"
  value = {
    for name, node in module.node : name => {
      vm_id        = node.vm_id
      ipv4_address = node.ipv4_address
    }
  }
}
