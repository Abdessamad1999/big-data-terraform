variable "prefix" {
  description = "Préfixe pour nommer les conteneurs"
  type        = string
}

variable "network_name" {
  description = "Nom du réseau Docker"
  type        = string
}

variable "worker_count" {
  description = "Nombre de Spark Workers"
  type        = number
  default     = 3
}

variable "master_ui_port" {
  description = "Port externe de la Web UI du Master"
  type        = number
  default     = 8080
}

variable "master_port" {
  description = "Port externe du Master (spark-submit)"
  type        = number
  default     = 7077
}

variable "spark_image" {
  description = "Image Docker Spark"
  type        = string
  default     = "bitnami/spark:3.5"
}

variable "namenode_host" {
  description = "Hostname du NameNode HDFS (dans le réseau Docker)"
  type        = string
}

variable "labels" {
  description = "Labels Docker communs"
  type        = map(string)
  default     = {}
}
