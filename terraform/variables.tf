variable "project" {
  description = "Nom du projet (utilisé comme préfixe)"
  type        = string
  default     = "mini-bigdata"
}

variable "env" {
  description = "Environnement (dev / staging / prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.env)
    error_message = "L'environnement doit être : dev, staging ou prod."
  }
}

variable "hdfs_datanode_count" {
  description = "Nombre de DataNodes HDFS"
  type        = number
  default     = 2

  validation {
    condition     = var.hdfs_datanode_count >= 1 && var.hdfs_datanode_count <= 5
    error_message = "Entre 1 et 5 DataNodes."
  }
}

variable "spark_worker_count" {
  description = "Nombre de Spark Workers"
  type        = number
  default     = 3

  validation {
    condition     = var.spark_worker_count >= 1 && var.spark_worker_count <= 10
    error_message = "Entre 1 et 10 Workers."
  }
}

variable "hdfs_namenode_port" {
  description = "Port Web UI du NameNode HDFS"
  type        = number
  default     = 9870
}

variable "hdfs_rpc_port" {
  description = "Port RPC du NameNode HDFS"
  type        = number
  default     = 9000
}

variable "spark_master_ui_port" {
  description = "Port Web UI du Spark Master"
  type        = number
  default     = 8080
}

variable "spark_master_port" {
  description = "Port API du Spark Master"
  type        = number
  default     = 7077
}

variable "hdfs_image" {
  description = "Image Docker pour HDFS"
  type        = string
  default     = "apache/hadoop:3"
}

variable "spark_image" {
  description = "Image Docker pour Spark"
  type        = string
  default     = "bitnami/spark:3.5"
}
