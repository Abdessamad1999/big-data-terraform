output "master_hostname" {
  description = "Hostname interne du Spark Master"
  value       = docker_container.spark_master.name
}

output "master_id" {
  description = "ID du conteneur Spark Master"
  value       = docker_container.spark_master.id
}

output "master_ip" {
  description = "IP interne du Spark Master"
  value       = docker_container.spark_master.network_data[0].ip_address
}

output "worker_names" {
  description = "Noms de tous les Workers"
  value       = docker_container.spark_worker[*].name
}

output "spark_master_url" {
  description = "URL Spark Master pour spark-submit"
  value       = "spark://${docker_container.spark_master.name}:7077"
}
