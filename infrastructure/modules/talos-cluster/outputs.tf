output "id" {
  description = "Changes when the cluster is built again, so what runs in it can be installed again"
  value       = terraform_data.new_cluster.id
}

output "nodes" {
  description = "Node name => IPv4 address, without prefix"
  value       = local.node_ips
}

output "talosconfig" {
  description = "Admin credentials for talosctl"
  value       = data.talos_client_configuration.admin.talos_config
  sensitive   = true
}

output "kubernetes" {
  description = "Admin credentials for the Kubernetes API, for other providers"
  sensitive   = true
  value = {
    host                   = talos_cluster_kubeconfig.admin.kubernetes_client_configuration.host
    cluster_ca_certificate = base64decode(talos_cluster_kubeconfig.admin.kubernetes_client_configuration.ca_certificate)
    client_certificate     = base64decode(talos_cluster_kubeconfig.admin.kubernetes_client_configuration.client_certificate)
    client_key             = base64decode(talos_cluster_kubeconfig.admin.kubernetes_client_configuration.client_key)
  }
}
