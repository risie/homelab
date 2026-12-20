terraform {
  required_version = ">= 1.12.0"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.127.0"
    }
  }
}

# Endpoint and API token come from fnox, profile "bootstrap" (a separate, more privileged token):
#   FNOX_PROFILE=bootstrap mise run tofu infrastructure/stacks/bootstrap -- plan
provider "proxmox" {
  insecure = true
}
