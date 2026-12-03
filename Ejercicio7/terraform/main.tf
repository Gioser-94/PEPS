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
    MasterSergio = {
      vm_id    = 111
      ip       = "172.16.90.161/24"
      hostname = "servidorMasterSergio"
      comandos = "true"
    }
    Nodo1Sergio = {
      vm_id    = 112
      ip       = "172.16.90.162/24"
      hostname = "servidorNodo1Sergio"
      comandos = "true"
    }
    Nodo2Sergio = {
      vm_id    = 113
      ip       = "172.16.90.163/24"
      hostname = "servidorNodo2Sergio"
      comandos = "true"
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
    dedicated = 3072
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