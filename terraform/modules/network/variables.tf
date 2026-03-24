variable "network_name" {
  description = "Nom du réseau Docker"
  type        = string
}

variable "labels" {
  description = "Labels Docker communs"
  type        = map(string)
  default     = {}
}
