variable "vm_id" {
  description = "Optional Proxmox VM ID. When set, ipv4_address is that VM's address in the lab subnet"
  type        = number
  default     = null
}
