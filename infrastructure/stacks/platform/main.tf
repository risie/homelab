module "proxmox" {
  source = "../../modules/proxmox"
}

module "talos_image" {
  source = "../../modules/talos-image"

  proxmox       = module.proxmox
  talos_version = "v1.14.9"
  sha256        = "a793846e0196e5a500547493b1df40b3aa5c5e0b2cdb662f8d3776e58375da76"
}

module "cluster" {
  source = "../../modules/talos-cluster"

  name               = "platform"
  proxmox            = module.proxmox
  image              = module.talos_image
  kubernetes_version = "v1.36.8"
  memory_mb          = 6144

  nodes = {
    "platform-1" = { vm_id = 111 }
  }
}
