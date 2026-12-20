# ---- Identity -------------------------------------------------------------------------------

variable "name" {
  description = "VM name in Proxmox (also its hostname via cloud-init)"
  type        = string
}

variable "node_name" {
  description = "Proxmox node to run on"
  type        = string
}

variable "vm_id" {
  description = "Fixed Proxmox VM ID. Pin it so the VM keeps its ID across rebuilds (null = next free ID)"
  type        = number
  default     = null
}

# ---- Size -----------------------------------------------------------------------------------

variable "cores" {
  description = "vCPU cores"
  type        = number
  default     = 2
}

variable "memory_mb" {
  description = "Dedicated memory in MB"
  type        = number
  default     = 2048
}

variable "os_disk_gb" {
  description = "OS disk size in GB (imported from the cloud image, then grown)"
  type        = number
  default     = 20
}

variable "data_disk_gb" {
  description = "Optional second disk in GB, for data. 0 = no data disk"
  type        = number
  default     = 0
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
