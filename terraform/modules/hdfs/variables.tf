variable "prefix" {
  description = "Préfixe pour nommer les conteneurs"
  type        = string
}

variable "network_name" {
  description = "Nom du réseau Docker"
  type        = string
}

variable "datanode_count" {
  description = "Nombre de DataNodes à déployer"
  type        = number
  default     = 2
}

variable "namenode_port" {
  description = "Port externe pour la Web UI du NameNode"
  type        = number
  default     = 9870
}

variable "rpc_port" {
  description = "Port externe RPC du NameNode"
  type        = number
  default     = 9000
}

variable "hdfs_image" {
  description = "Image Docker Hadoop"
  type        = string
  default     = "apache/hadoop:3"
}

variable "labels" {
  description = "Labels Docker communs"
  type        = map(string)
  default     = {}
}
