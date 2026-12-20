# A module only says which providers it needs. Provider configuration (endpoint, token, insecure)
# belongs in the stack that calls it, so the module can be used with count/for_each.
terraform {
  required_version = ">= 1.12.0"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.127.0"
    }
  }
}
