variable "cloud_img_url" {
  default = "https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
}

variable "pool" {
  description = "vm pool"
  default = "default"
}

variable "capacity" {
  description = "vm disk capacity"
  default = "2147483648"
}

variable "memory" {
  description = "vm disk memory"
  default = "1048576"
}

variable "vcpu" {
  description = "vm cpu"
  default = "1"
}

variable "libvirt_network" {
  type    = string
  description = "vm network"
  default = "default"
}


variable "root_password" {
  type      = string
  sensitive = true
}

variable "ssh_public_key" {
  type = string
  sensitive = true
}

variable "instance-id" {
  type      = string
}

variable "local-hostname" {
  type = string
}


variable "dhcp4" {
  type      = string
}

variable "ip_address4" {
  type = string
}

variable "gateway4" {
  type      = string
}

variable "dns1" {
  type = string
}

variable "dns2" {
  type = string
}

