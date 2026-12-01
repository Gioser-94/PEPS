terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.112"
    }
  }
}

provider "proxmox" {
  endpoint  = "https://172.16.90.200:8006/"
  api_token = var.proxmox_api_token
  insecure  = true
}

variable "proxmox_api_token" {
  type      = string
  sensitive = true
}

# Datos de cada máquina (igual que la lista del Vagrantfile)
locals {
  vms = {
    BBDDSergio = {
      vm_id    = 101
      ip       = "172.16.90.151/24"
      hostname = "servidorBBDDSergio"
      comandos = "apt-get install -y python3-pip"
    }
    WEB2Sergio = {
      vm_id    = 102
      ip       = "172.16.90.152/24"
      hostname = "servidorWebSergio"
      comandos = "apt-get install -y nginx"
    }
    WEB3Sergio = {
      vm_id    = 103
      ip       = "172.16.90.153/24"
      hostname = "servidorWeb2Sergio"
      comandos = "apt-get upgrade -y && apt-get install -y apache2"
    }
  }
}

resource "proxmox_virtual_environment_vm" "maquina" {
  for_each  = local.vms
  name      = each.key            # Nombre de la máquina en Proxmox
  vm_id     = each.value.vm_id
  node_name = "pve"

  clone {
    vm_id = 500                   # Tu plantilla
  }
  cpu {
    cores = 2
    type  = "host"
  }
  memory {
    dedicated = 1024
  }
  network_device {
    bridge = "vmbr0"
  }

  initialization {
    ip_config {
      ipv4 {
        address = each.value.ip
        gateway = "172.16.90.2"
      }
    }
    user_account {
      username = "ubuntu"
      keys     = [trimspace(file(pathexpand("~/.ssh/id_rsa.pub")))]
    }
  }

  # Provisión: hostname + paquetes
  provisioner "remote-exec" {
    inline = [
      "sudo hostnamectl set-hostname ${each.value.hostname}",
      "sudo apt-get update",
      "sudo DEBIAN_FRONTEND=noninteractive bash -c '${each.value.comandos}'"
    ]
    connection {
      type        = "ssh"
      user        = "ubuntu"
      host        = split("/", each.value.ip)[0]
      private_key = file(pathexpand("~/.ssh/id_rsa"))
      timeout     = "10m"
    }
  }

  started = true
}