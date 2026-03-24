# ─────────────────────────────────────────────────────────────
# modules/network/main.tf
# Crée le réseau Docker partagé par tous les conteneurs
# ─────────────────────────────────────────────────────────────
terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

resource "docker_network" "bigdata" {
  name   = var.network_name
  driver = "bridge"

  # Sous-réseau dédié au cluster Big Data
  ipam_config {
    subnet  = "172.28.0.0/16"
    gateway = "172.28.0.1"
  }

  labels {
    label = "project"
    value = var.labels["project"]
  }
  labels {
    label = "managedby"
    value = var.labels["managedby"]
  }
}
