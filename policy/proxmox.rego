package main

import rego.v1

# METADATA
# title: PVE-001 Every VM network card has the Proxmox firewall switched on
# description: >-
#   Proxmox filters a VM's traffic outside the VM, so the rules still hold if the VM is taken over.
#   A network card without the flag skips every firewall rule.
# related_resources:
#   - https://pve.proxmox.com/wiki/Firewall
deny contains msg if {
	some name
	card := input.resource.proxmox_virtual_environment_vm[name][_].network_device[_]
	not card.firewall == true
	msg := sprintf("PVE-001: VM %q has a network card without firewall = true", [name])
}
