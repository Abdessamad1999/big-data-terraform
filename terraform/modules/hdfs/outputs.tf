output "namenode_hostname" {
  description = "Hostname interne du NameNode dans le réseau Docker"
  value       = docker_container.namenode.name
}

output "namenode_id" {
  description = "ID du conteneur NameNode"
  value       = docker_container.namenode.id
}

output "namenode_ip" {
  description = "IP interne du NameNode"
  value       = docker_container.namenode.network_data[0].ip_address
}

output "datanode_names" {
  description = "Noms de tous les DataNodes"
  value       = docker_container.datanode[*].name
}

output "datanode_ids" {
  description = "IDs de tous les DataNodes"
  value       = docker_container.datanode[*].id
}

output "hdfs_uri" {
  description = "URI HDFS interne (pour les applications dans le cluster)"
  value       = "hdfs://${docker_container.namenode.name}:9000"
}
