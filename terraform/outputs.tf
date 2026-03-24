# ─────────────────────────────────────────────────────────────
# outputs.tf — Valeurs exposées après terraform apply
# ─────────────────────────────────────────────────────────────

output "hdfs_namenode_ui" {
  description = "URL Web UI du NameNode HDFS"
  value       = "http://localhost:${var.hdfs_namenode_port}"
}

output "hdfs_namenode_rpc" {
  description = "Adresse RPC du NameNode HDFS (pour les clients)"
  value       = "hdfs://localhost:${var.hdfs_rpc_port}"
}

output "spark_master_ui" {
  description = "URL Web UI du Spark Master"
  value       = "http://localhost:${var.spark_master_ui_port}"
}

output "spark_master_url" {
  description = "URL du Spark Master (pour spark-submit)"
  value       = "spark://localhost:${var.spark_master_port}"
}

output "hdfs_namenode_hostname" {
  description = "Hostname interne du NameNode (dans le réseau Docker)"
  value       = module.hdfs.namenode_hostname
}

output "spark_master_hostname" {
  description = "Hostname interne du Spark Master (dans le réseau Docker)"
  value       = module.spark.master_hostname
}

output "datanode_count" {
  description = "Nombre de DataNodes déployés"
  value       = var.hdfs_datanode_count
}

output "spark_worker_count" {
  description = "Nombre de Spark Workers déployés"
  value       = var.spark_worker_count
}

output "network_name" {
  description = "Nom du réseau Docker"
  value       = module.network.network_name
}
