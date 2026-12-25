terraform {
  required_version = ">= 1.12.0"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.127.0"
    }
    talos = {
      source  = "siderolabs/talos"
      version = ">= 0.12.0"
    }
    http = {
      source  = "hashicorp/http"
      version = ">= 3.6.0"
    }
  }
}
