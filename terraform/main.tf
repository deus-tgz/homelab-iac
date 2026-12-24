resource "proxmox_virtual_environment_vm" "nodes" {
  for_each = var.vms

  name        = each.key
  description = "Managed by Terraform"
  node_name   = "proxmox"
  vm_id       = each.value.vm_id

  clone {
    vm_id = 9000
    full  = true
  }

  agent {
    enabled = true
    timeout = "5m"
  }

  cpu {
    cores = each.value.cores
    type  = "host"
    units = each.value.cpu_units
  }

  memory {
    dedicated = each.value.memory
    floating  = each.value.floating
  }

  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    size         = each.value.disk_gb
    discard      = "on"
    iothread     = true
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

  dynamic "hostpci" {
    for_each = each.key == "rocky-prod-01" ? [1] : []
    content {
      device  = "hostpci0"
      mapping = "igpu"
      pcie    = false
      rombar  = true
      xvga    = false
    }
  }

  initialization {
    ip_config {
      ipv4 {
        address = each.value.ip_cidr
        gateway = each.value.ip_cidr == "dhcp" ? null : "192.168.0.1"
      }
    }

    user_account {
      username = "devops"
      keys     = [trimspace(var.ssh_public_key)]
    }
  }
}
