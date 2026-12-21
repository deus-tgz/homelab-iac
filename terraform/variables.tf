variable "proxmox_endpoint" {
  description = "Proxmox VE API URL"
  type        = string
  default     = "https://192.168.0.137:8006/"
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
    vm_id   = number
    cores   = number
    memory  = number
    disk_gb = number
    ip_cidr = string
  }))
  default = {
    "rocky-lab-01" = {
      vm_id   = 201
      cores   = 2
      memory  = 2048
      disk_gb = 20
      ip_cidr = "dhcp"
    }
    "rocky-prod-01" = {
      vm_id   = 202
      cores   = 4
      memory  = 10240
      disk_gb = 40
      ip_cidr = "192.168.0.50/24"
    }
    "rocky-obs-01" = {
      vm_id   = 203
      cores   = 2
      memory  = 2048
      disk_gb = 30
      ip_cidr = "192.168.0.51/24"
    }
  }
}
