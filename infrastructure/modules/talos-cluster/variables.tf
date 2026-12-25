variable "nodes" {
  description = "Node name => VM ID (201 gives 10.10.0.201) and the Proxmox node it runs on. Every node is a control plane that also runs workloads"
  type = map(object({
    vm_id        = number
    proxmox_node = string
  }))

  validation {
    condition     = length(var.nodes) % 2 == 1
    error_message = "Use an odd number of nodes (1, 3 or 5): etcd needs a majority, so an even number adds risk without adding tolerance."
  }
}

variable "image_file" {
  description = "File name of the Talos image in local:import, downloaded by stacks/images"
  type        = string
}

variable "cores" {
  description = "CPU cores per node"
  type        = number
  default     = 4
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

variable "disk_gb" {
  description = "System disk per node in GB"
  type        = number
  default     = 100

  validation {
    condition     = var.disk_gb >= 10
    error_message = "Talos needs at least 10 GB."
  }
}

variable "datastore_id" {
  description = "Proxmox storage for the VM disks"
  type        = string
  default     = "local-lvm"
}
