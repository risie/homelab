module "network" {
  source = "../../modules/lab-network"
}

module "talos_image" {
  source = "../../modules/talos-image"

  talos_version = "v1.14.9"
  sha256        = "253c1eca4f03ebda436a7356a21e7c2fedd1f77d107109a8f7b9ad2e0a688588"
}

module "cluster" {
  source = "../../modules/talos-cluster"

  name               = "platform"
  api_vip            = module.network.api_ips.platform
  image              = module.talos_image
  kubernetes_version = "v1.36.8"
  memory_mb          = 6144

  nodes = {
    "platform-1" = { vm_id = 111, proxmox_node = "proxmox" }
  }
}
