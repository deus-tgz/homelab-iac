variable "proxmox_endpoint" {
  description = "Proxmox VE API URL"
  type        = string
  default     = "https://192.168.0.137:8006"
}

variable "proxmox_api_token" {
  description = "Proxmox API token (format: user@realm!tokenid=secret)"
  type        = string
  sensitive   = true
}

variable "ssh_public_key" {
  description = "Public SSH key injected via Cloud-Init"
  type        = string
}

variable "vms" {
  description = "Map of VMs to clone from the Rocky 9 template"
  type = map(object({
    vm_id     = number
    cores     = number
    cpu_units = number
    memory    = number
    floating  = number
    disk_gb   = number
    ip_cidr   = string
  }))
  default = {
    "rocky-lab-01" = {
      vm_id     = 201
      cores     = 2
      cpu_units = 512
      memory    = 4096
      floating  = 2048
      disk_gb   = 20
      ip_cidr   = "dhcp"
    }
    "rocky-prod-01" = {
      vm_id     = 202
      cores     = 4
      cpu_units = 1024
      memory    = 10240
      floating  = 0
      disk_gb   = 64
      ip_cidr   = "192.168.0.50/24"
    }
    "rocky-obs-01" = {
      vm_id     = 203
      cores     = 2
      cpu_units = 1024
      memory    = 3072
      floating  = 0
      disk_gb   = 30
      ip_cidr   = "192.168.0.51/24"
    }
  }
}
