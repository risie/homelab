# ---- Identity -------------------------------------------------------------------------------

variable "name" {
  description = "VM name in Proxmox (also its hostname via cloud-init)"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,61}[a-z0-9]$", var.name))
    error_message = "name must be a valid hostname: lowercase letters, digits and dashes, starting with a letter."
  }
}

variable "node_name" {
  description = "Proxmox node to run on"
  type        = string
}

variable "vm_id" {
  description = "Fixed Proxmox VM ID. Pin it so the VM keeps its ID across rebuilds (null = next free ID)"
  type        = number
  default     = null

  validation {
    condition     = var.vm_id == null || (var.vm_id >= 100 && var.vm_id <= 999999999)
    error_message = "vm_id must be 100 or higher (Proxmox reserves lower IDs)."
  }
}

# ---- Size -----------------------------------------------------------------------------------

variable "size" {
  description = "Size preset: small (2 vCPU, 2 GB), medium (2 vCPU, 4 GB) or large (4 vCPU, 6 GB). Add a preset in locals.tf rather than one-off numbers"
  type        = string
  default     = "small"

  validation {
    condition     = contains(["small", "medium", "large"], var.size)
    error_message = "size must be one of: small, medium, large."
  }
}

variable "os_disk_gb" {
  description = "OS disk size in GB (imported from the cloud image, then grown)"
  type        = number
  default     = 20

  validation {
    condition     = var.os_disk_gb >= 10 && var.os_disk_gb <= 500
    error_message = "os_disk_gb must be between 10 and 500."
  }
}

variable "data_disk_gb" {
  description = "Optional second disk in GB, for data. 0 = no data disk"
  type        = number
  default     = 0

  validation {
    condition     = var.data_disk_gb >= 0 && var.data_disk_gb <= 2000
    error_message = "data_disk_gb must be between 0 and 2000."
  }
}

variable "datastore_id" {
  description = "Storage for the VM's disks"
  type        = string
  default     = "local-lvm"
}

# ---- Image and access -----------------------------------------------------------------------

variable "image_id" {
  description = "Proxmox file ID of the cloud image to import, e.g. local:import/noble-...qcow2. Downloaded by the stack, not here, so many VMs can share one image"
  type        = string
}

variable "username" {
  description = "Login user created by cloud-init"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key" {
  description = "SSH public key for the login user (key-only login)"
  type        = string

  validation {
    condition     = can(regex("^ssh-ed25519 ", trimspace(var.ssh_public_key)))
    error_message = "ssh_public_key must be an ed25519 public key."
  }
}

variable "agent_enabled" {
  description = "Enable the QEMU guest agent. Only true once the image has qemu-guest-agent, or Tofu waits for it"
  type        = bool
  default     = false
}

# ---- Network --------------------------------------------------------------------------------

variable "bridge" {
  description = "Proxmox bridge for the NIC"
  type        = string
  default     = "vmbr0"
}

variable "mac_address" {
  description = "Fixed MAC, so a DHCP reservation gives the same IP after a rebuild (null = Proxmox picks a random one)"
  type        = string
  default     = null

  validation {
    condition     = var.mac_address == null || can(regex("^BC:24:11(:[0-9A-F]{2}){3}$", var.mac_address))
    error_message = "mac_address must use Proxmox's prefix and upper case, e.g. BC:24:11:00:00:01."
  }
}

variable "nic_firewall" {
  description = "Proxmox firewall on the NIC. Secure default; set false only with a reason"
  type        = bool
  default     = true
}

# ---- Lifecycle ------------------------------------------------------------------------------

variable "started" {
  description = "Run the VM. false = powered off but kept (frees its RAM on the host)"
  type        = bool
  default     = true
}

variable "on_boot" {
  description = "Start the VM when the host boots"
  type        = bool
  default     = true
}

variable "protection" {
  description = "Proxmox deletion protection: blocks removing the VM or its disks until turned off. Use for long-lived VMs"
  type        = bool
  default     = false
}
