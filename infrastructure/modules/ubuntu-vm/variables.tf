# ---- Identity -------------------------------------------------------------------------------

variable "name" {
  description = "VM name in Proxmox (also its hostname via cloud-init)"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,61}[a-z0-9]$", var.name))
    error_message = "name must be a valid hostname: lowercase letters, digits and dashes, starting with a letter."
  }
}

variable "vm_id" {
  description = "Proxmox VM ID, pinned. Also gives the VM its address: VM 201 => 10.10.0.201"
  type        = number

  validation {
    condition     = var.vm_id >= 100 && var.vm_id <= 254
    error_message = "vm_id must be 100 to 254: Proxmox reserves IDs below 100, and the ID must fit in the lab subnet."
  }
}

variable "node_name" {
  description = "Proxmox node to run on"
  type        = string
  default     = "proxmox"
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

variable "image_file" {
  description = "File name of the cloud image in local:import, downloaded by stacks/images. Bump it there and here; running VMs ignore the change"
  type        = string
  default     = "noble-server-cloudimg-amd64-20261215.qcow2"
}

variable "username" {
  description = "Login user created by cloud-init"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key_file" {
  description = "Path to the SSH public key for the login user (key-only login)"
  type        = string
  default     = "~/.ssh/homelab_ed25519.pub"

  validation {
    condition     = can(regex("^ssh-ed25519 ", file(pathexpand(var.ssh_public_key_file))))
    error_message = "ssh_public_key_file must point to an ed25519 public key."
  }
}

variable "agent_enabled" {
  description = "Enable the QEMU guest agent. Only true once the image has qemu-guest-agent, or Tofu waits for it"
  type        = bool
  default     = false
}

# ---- Network --------------------------------------------------------------------------------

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
