output "nodes" {
  description = "Node name => IPv4 address"
  value       = module.cluster.nodes
}

output "talosconfig" {
  description = "Admin credentials for talosctl"
  value       = module.cluster.talosconfig
  sensitive   = true
}
