terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

variable "web_port" {
  default = 8080
}

resource "docker_network" "app" {
  name = "iac_net"
}

resource "docker_image" "nginx" {
  name = "nginx:alpine"
}

resource "docker_image" "postgres" {
  name = "postgres:16-alpine"
}

resource "docker_container" "web" {
  name  = "iac_web"
  image = docker_image.nginx.image_id
  networks_advanced { name = docker_network.app.name }
  ports {
    internal = 80
    external = var.web_port
  }
}

resource "docker_container" "db" {
  name  = "iac_db"
  image = docker_image.postgres.image_id
  env   = ["POSTGRES_PASSWORD=example"]
  networks_advanced { name = docker_network.app.name }
}

output "web_url" {
  value = "http://localhost:${var.web_port}"
}
