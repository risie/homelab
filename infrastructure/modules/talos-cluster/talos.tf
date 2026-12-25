locals {
  # The VM ID is unique in Proxmox, so two nodes can never get the same address.
  node_ips = { for name, node in var.nodes : name => cidrhost(var.proxmox.network.cidr, node.vm_id) }

  # One address for the Kubernetes API that moves between the nodes.
  api_ip = var.proxmox.api_ips[var.name]

  # etcd is started once, on one node. The others join it.
  bootstrap_node = sort(keys(var.nodes))[0]
  bootstrap_ip   = local.node_ips[local.bootstrap_node]

  cluster_endpoint = "https://${local.api_ip}:6443"

  # The config format the patches below are written for, not the version the nodes run.
  config_version = "v1.14.9"

  # Only what differs from the Talos defaults, which already bring Pod Security,
  # encryption of Kubernetes Secrets in etcd and audit logging.
  config_patches = [for patch in [
    { kind = "LinkAliasConfig", name = "lan", selector = { match = "link.driver == \"virtio_net\"" } },
    { kind = "Layer2VIPConfig", name = local.api_ip, link = "lan" },

    # Control planes also run workloads.
    { kind = "KubeNodeConfig", taints = { "node-role.kubernetes.io/control-plane" = { "$patch" = "delete" } } },

    # Cilium replaces both.
    { kind = "KubeFlannelCNIConfig", "$patch" = "delete" },
    { kind = "KubeProxyConfig", enabled = false },
  ] : yamlencode(merge({ apiVersion = "v1alpha1" }, patch))]
}

# The cluster's root keys. They live in the state, so the state must be encrypted.
resource "talos_machine_secrets" "this" {
  talos_version = local.config_version

  lifecycle {
    # New keys would lock us out of the running cluster.
    prevent_destroy = true
  }
}

# Ephemeral: the full machine config holds the root keys, so it never reaches the state or a plan file.
ephemeral "talos_machine_configuration" "node" {
  cluster_name       = var.name
  cluster_endpoint   = local.cluster_endpoint
  machine_type       = "controlplane"
  machine_secrets    = talos_machine_secrets.this.machine_secrets
  talos_version      = local.config_version
  kubernetes_version = var.kubernetes_version
  config_patches     = local.config_patches
}

resource "talos_machine" "node" {
  for_each = var.nodes

  node                            = local.node_ips[each.key]
  image                           = var.image.installer
  drain_on_upgrade                = false # one node: there is nowhere to move the pods
  machine_configuration_wo        = ephemeral.talos_machine_configuration.node.machine_configuration
  ignore_kubernetes_upgrade_drift = true

  # Not the write-only variant: with it the provider can't read the node, so it can't detect drift.
  client_configuration = talos_machine_secrets.this.client_configuration

  lifecycle {
    # A new VM starts empty and needs its config again.
    replace_triggered_by = [proxmox_virtual_environment_vm.node[each.key].id]
  }
}

# Changes when the first node gets a new VM. The cluster is then empty and has to be built again.
resource "terraform_data" "new_cluster" {
  triggers_replace = proxmox_virtual_environment_vm.node[local.bootstrap_node].id
}

# Starts etcd, then owns Kubernetes upgrades.
resource "talos_cluster" "this" {
  node                 = local.bootstrap_ip
  control_plane_nodes  = values(local.node_ips)
  client_configuration = talos_machine_secrets.this.client_configuration
  kubernetes_version   = var.kubernetes_version

  depends_on = [talos_machine.node]

  lifecycle {
    replace_triggered_by = [terraform_data.new_cluster]
  }
}

data "talos_client_configuration" "admin" {
  cluster_name         = var.name
  client_configuration = talos_machine_secrets.this.client_configuration
  endpoints            = values(local.node_ips)
  nodes                = values(local.node_ips)
}

resource "talos_cluster_kubeconfig" "admin" {
  node                 = local.bootstrap_ip
  client_configuration = talos_machine_secrets.this.client_configuration

  depends_on = [talos_cluster.this]
}

# talos_cluster is done before the Kubernetes API answers on the shared address, so wait for that too.
data "http" "api_ready" {
  url             = "${local.cluster_endpoint}/readyz"
  ca_cert_pem     = base64decode(talos_cluster_kubeconfig.admin.kubernetes_client_configuration.ca_certificate)
  client_cert_pem = base64decode(talos_cluster_kubeconfig.admin.kubernetes_client_configuration.client_certificate)
  client_key_pem  = base64decode(talos_cluster_kubeconfig.admin.kubernetes_client_configuration.client_key)

  retry {
    attempts     = 60
    min_delay_ms = 5000
    max_delay_ms = 5000
  }

  # Without this, a rebuild would ask the old cluster while planning.
  depends_on = [talos_cluster.this]

  lifecycle {
    postcondition {
      condition     = self.status_code == 200
      error_message = "The Kubernetes API at ${local.cluster_endpoint} is not ready."
    }
  }
}
