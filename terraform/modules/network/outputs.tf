output "network_name" {
  description = "Nom du réseau Docker créé"
  value       = docker_network.bigdata.name
}

output "network_id" {
  description = "ID du réseau Docker"
  value       = docker_network.bigdata.id
}

output "network_subnet" {
  description = "Sous-réseau du réseau Docker"
  value       = "172.28.0.0/16"
}
