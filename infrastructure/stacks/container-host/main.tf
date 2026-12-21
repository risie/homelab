module "container_host" {
  source       = "../../modules/vm"
  name         = "container-host"
  vm_id        = 100
  size         = "large"
  os_disk_gb   = 80
  data_disk_gb = 200
  # Kept as it is today. TODO: decide whether the VM should use the Proxmox firewall.
  nic_firewall = false
  # Set false to power it off and free 6 GB for the k8s lab. The VM and its disks are kept.
  started    = false
  protection = false
}
