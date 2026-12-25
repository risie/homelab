package main

import rego.v1

vm(card) := {"resource": {"proxmox_virtual_environment_vm": {"demo": [{"network_device": [card]}]}}}

test_firewall_on_is_allowed if {
	count(deny) == 0 with input as vm({"firewall": true})
}

test_firewall_off_is_denied if {
	count(deny) == 1 with input as vm({"firewall": false})
}

test_missing_firewall_is_denied if {
	count(deny) == 1 with input as vm({"bridge": "labnet"})
}
