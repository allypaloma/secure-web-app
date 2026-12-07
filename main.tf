terraform {
  required_version = ">= 1.5.0"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_image" "flask_app" {
  name = "secure-web-app-flask:latest"
  build {
    context    = "${path.module}/app"
    dockerfile = "Dockerfile"
  }
  triggers = {
    app_py     = filemd5("${path.module}/app/app.py")
    dockerfile = filemd5("${path.module}/app/Dockerfile")
  }
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = false
}

resource "docker_network" "app_net" {
  name   = "secure_web_net"
  driver = "bridge"
}

resource "docker_container" "flask" {
  name  = "flask_app"
  image = docker_image.flask_app.image_id

  networks_advanced {
    name = docker_network.app_net.name
  }
  # NO ports block -> Flask is private
}

resource "docker_container" "nginx" {
  name  = "nginx_proxy"
  image = docker_image.nginx.image_id

  ports {
    internal = 80
    external = 8080
    ip       = "127.0.0.1"
  }

  mounts {
    target    = "/etc/nginx/conf.d/default.conf"
    source    = abspath("${path.module}/nginx/default.conf")
    type      = "bind"
    read_only = true
  }

  networks_advanced {
    name = docker_network.app_net.name
  }

  depends_on = [docker_container.flask]
}
