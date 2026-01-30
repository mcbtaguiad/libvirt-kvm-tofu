terraform {
  required_providers {
    libvirt = {
      source = "dmacvicar/libvirt"
    }
  }
}



resource "libvirt_volume" "vm_base" {
  name   = "${var.instance-id}-base.qcow2"
  pool   = var.pool
  target = {
    format = {
      type = "qcow2"
    }
  }
  create = {
    content = {
      url = var.cloud_img_url
    }
  }
}


resource "libvirt_volume" "vm_disk" {
  name   = "${var.instance-id}-vm.qcow2"
  pool   = var.pool
  target = {
    format = {
      type = "qcow2"
    }
  }
  capacity = var.capacity

  backing_store = {
    path   = libvirt_volume.vm_base.path
    format = {
      type = "qcow2"
    }
  }
}


#data "template_file" "user_data" {
#  template = file("${path.module}/cloud_init.cfg")
#}

#data "template_file" "network_config" {
#  template = file("${path.module}/network_config.cfg")
#}

#data "template_file" "meta_data" {
#  template = file("${path.module}/meta_data.cfg")
#}


# Cloud-init seed ISO.
resource "libvirt_cloudinit_disk" "vm_seed" {
  name = "${var.instance-id}-cloudinit"

  user_data = templatefile(
    "${path.module}/cloud_init.cfg.tmpl",
    {
      root_password  = var.root_password
      ssh_public_key = var.ssh_public_key
    }
  )

  meta_data = templatefile(
    "${path.module}/meta_data.cfg.tmpl",
    {
      instance-id = var.instance-id
      local-hostname = var.local-hostname
    }
  )

  #network_config = data.template_file.network_config.rendered 
  network_config = templatefile(
    "${path.module}/network_config.cfg.tmpl",
    {
      dhcp4 = var.dhcp4
      ip_address4 = var.ip_address4
      gateway4 = var.gateway4
      dns1 = var.dns1
      dns2 = var.dns2
    }
  )
}


# Upload the cloud-init ISO into the pool.
resource "libvirt_volume" "vm_seed_volume" {
  name = "${var.instance-id}.iso"
  pool = "default"

  create = {
    content = {
      url = libvirt_cloudinit_disk.vm_seed.path
    }
  }
}


# Virtual machine definition.
resource "libvirt_domain" "vm" {
  name   = "${var.instance-id}"
  memory = var.memory
  memory_unit   = "MiB"
  vcpu   = var.vcpu
  type   = "kvm"

  os = {
    type         = "hvm"
    type_arch    = "x86_64"
    type_machine = "q35"
  }

  devices = {
    disks = [
      {
        source = {
          volume = {
            pool   = libvirt_volume.vm_disk.pool
            volume = libvirt_volume.vm_disk.name
          }
        }
        target = {
          dev = "vda"
          bus = "virtio"
        }
        driver = {
          type = "qcow2"
        }
      },
      {
        device = "cdrom"
        source = {
          volume = {
            pool   = libvirt_volume.vm_seed_volume.pool
            volume = libvirt_volume.vm_seed_volume.name
          }
        }
        target = {
          dev = "sda"
          bus = "sata"
        }
      }
    ]

    interfaces = [
      {
        type  = "network"
        model = { type = "virtio" }
        source = {
          network = {
            network = "default"
          }
        }
      },
      {
        type  = "bridge"
        model = { type = "virtio" }
        source = {
          bridge = {
            bridge = "br0"
          }
        }
      }
    ]

    graphics = [
      {
        vnc = {
          auto_port = true
          listen   = "127.0.0.1"
        }
      }
    ]
  }

  running = true
}