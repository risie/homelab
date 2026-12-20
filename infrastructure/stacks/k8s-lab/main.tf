module "node" {
  source = "../../modules/vm"
  for_each = {
    "k8s-cp-1" = 201
    "k8s-w-1"  = 202
    "k8s-w-2"  = 203
  }

  name       = each.key
  vm_id      = each.value
  size       = "small"
  os_disk_gb = 30
  on_boot    = false
}
