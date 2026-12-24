locals {
  sizes = {
    small  = { cores = 2, memory_mb = 2048 }
    medium = { cores = 2, memory_mb = 4096 }
    large  = { cores = 4, memory_mb = 6144 }
  }

  size = local.sizes[var.size]
}
