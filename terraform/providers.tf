terraform {
  required_version = ">= 1.6.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  # Linux / WSL2 / macOS
  host = "unix:///var/run/docker.sock"

  # Windows natif (décommenter si besoin) :
  # host = "npipe:////./pipe/docker_engine"
}
