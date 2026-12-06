output "network_name" {
  value = docker_network.app_net.name
}

output "app_url" {
  value = "http://127.0.0.1:8080"
}

output "health_url" {
  value = "http://127.0.0.1:8080/health"
}
