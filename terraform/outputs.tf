output "vm_ipv4_addresses" {
  description = "IPv4 addresses reported by qemu-guest-agent"
  value = {
    for name, vm in proxmox_virtual_environment_vm.nodes :
    name => flatten(vm.ipv4_addresses)
  }
}
