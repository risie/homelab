output "nodes" {
  description = "Node name => IPv4 address, without prefix"
  value       = local.node_ips
}

output "talosconfig" {
  description = "Admin credentials for talosctl"
  value       = data.talos_client_configuration.admin.talos_config
  sensitive   = true
}
