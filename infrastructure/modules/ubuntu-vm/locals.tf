locals {
  sizes = {
    small  = { cores = 2, memory_mb = 2048 } # k8s lab nodes
    medium = { cores = 2, memory_mb = 4096 }
    large  = { cores = 4, memory_mb = 6144 } # container host
  }

  size = local.sizes[var.size]
}
