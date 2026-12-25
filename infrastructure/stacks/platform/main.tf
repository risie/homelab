module "cluster" {
  source = "../../modules/talos-cluster"

  image_file = "talos-v1.14.9-nocloud-amd64.qcow2"
  memory_mb  = 6144

  nodes = {
    "platform-1" = { vm_id = 111, proxmox_node = "proxmox" }
  }
}
