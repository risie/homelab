output "nodes" {
  description = "Node name => IPv4 address, without prefix"
  value       = { for name, network in module.network : name => split("/", network.ipv4_address)[0] }
}
