variable "talos_version" {
  description = "Talos version, e.g. v1.14.9"
  type        = string
}

variable "sha256" {
  description = "Checksum of the disk image for this version"
  type        = string
}

variable "node_name" {
  description = "Proxmox node to download the image to"
  type        = string
  default     = "proxmox"
}
