variable "talos_version" {
  description = "Talos version, e.g. v1.14.9"
  type        = string
}

variable "sha256" {
  description = "Checksum of the disk image for this version"
  type        = string
}

variable "proxmox" {
  description = "Where to download the image, from modules/proxmox"
  type = object({
    host          = string
    image_storage = string
  })
}
