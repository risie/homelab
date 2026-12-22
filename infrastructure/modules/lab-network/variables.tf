variable "vm_id" {
  description = "Optional Proxmox VM ID. When set, ipv4_address is that VM's address in the lab subnet"
  type        = number
  default     = null
}

variable "node_name" {
  description = "Proxmox node whose DNS settings the lab uses"
  type        = string
  default     = "proxmox"
}
