variable "name" {
  description = "Cluster name"
  type        = string
}

variable "proxmox" {
  description = "Where the cluster runs, from modules/proxmox. The cluster's name must have an address in api_ips"
  type = object({
    host       = string
    vm_storage = string
    api_ips    = map(string)
    network = object({
      vnet        = string
      cidr        = string
      gateway     = string
      dns_domain  = string
      dns_servers = list(string)
    })
  })
}

variable "image" {
  description = "Talos to run, from modules/talos-image: the disk for a node's first boot and the installer. A new version upgrades the nodes"
  type = object({
    id        = string
    installer = string
  })
}

variable "kubernetes_version" {
  description = "Kubernetes version, e.g. v1.36.8. Changing it upgrades the cluster"
  type        = string
}

variable "nodes" {
  description = "Node name => VM ID, which also gives the address (111 is 10.10.0.111), and optionally another Proxmox host. Every node is a control plane that also runs workloads"
  type = map(object({
    vm_id = number
    host  = optional(string)
  }))

  validation {
    condition     = alltrue([for node in var.nodes : node.vm_id >= 100 && node.vm_id <= 254])
    error_message = "Use a VM ID from 100 to 254: it's also the last part of the node's address."
  }

  validation {
    condition     = length(var.nodes) % 2 == 1
    error_message = "Use an odd number of nodes (1, 3 or 5): etcd needs a majority, so an even number adds risk without adding tolerance."
  }
}

variable "memory_mb" {
  description = "Memory per node in MB. Talos recommends at least 4096 for a control plane"
  type        = number
  default     = 4096

  validation {
    condition     = var.memory_mb >= 2048
    error_message = "A Talos control plane needs at least 2048 MB."
  }
}
