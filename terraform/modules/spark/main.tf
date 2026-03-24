# ─────────────────────────────────────────────────────────────
# modules/spark/main.tf
# Déploie : 1 Spark Master + N Workers
# ─────────────────────────────────────────────────────────────
terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

locals {
  master_name = "${var.prefix}-spark-master"
}

# ── Pull de l'image Spark ────────────────────────────────────
resource "docker_image" "spark" {
  name         = var.spark_image
  keep_locally = true
}

# ── Spark Master ──────────────────────────────────────────────
resource "docker_container" "spark_master" {
  name  = local.master_name
  image = docker_image.spark.image_id

  restart = "unless-stopped"

  env = [
    "SPARK_MODE=master",
    "SPARK_RPC_AUTHENTICATION_ENABLED=no",
    "SPARK_RPC_ENCRYPTION_ENABLED=no",
    "SPARK_LOCAL_STORAGE_ENCRYPTION_ENABLED=no",
    "SPARK_SSL_ENABLED=no",
    "SPARK_MASTER_HOST=${local.master_name}",
    "SPARK_MASTER_PORT=7077",
    "SPARK_MASTER_WEBUI_PORT=8080",
    # Intégration HDFS
    "HADOOP_CONF_DIR=/opt/bitnami/spark/conf",
    "SPARK_HADOOP_fs_defaultFS=hdfs://${var.namenode_host}:9000",
  ]

  # Web UI
  ports {
    internal = 8080
    external = var.master_ui_port
  }

  # Port API
  ports {
    internal = 7077
    external = var.master_port
  }

  networks_advanced {
    name = var.network_name
  }

  healthcheck {
    test         = ["CMD-SHELL", "curl -sf http://localhost:8080 || exit 1"]
    interval     = "30s"
    timeout      = "10s"
    retries      = 5
    start_period = "45s"
  }

  labels {
    label = "role"
    value = "spark-master"
  }
  labels {
    label = "project"
    value = var.labels["project"]
  }
}

# ── Spark Workers (count) ─────────────────────────────────────
resource "docker_container" "spark_worker" {
  count = var.worker_count
  name  = "${var.prefix}-spark-worker-${count.index + 1}"
  image = docker_image.spark.image_id

  restart = "unless-stopped"

  env = [
    "SPARK_MODE=worker",
    "SPARK_MASTER_URL=spark://${local.master_name}:7077",
    "SPARK_WORKER_MEMORY=1G",
    "SPARK_WORKER_CORES=1",
    "SPARK_RPC_AUTHENTICATION_ENABLED=no",
    "SPARK_RPC_ENCRYPTION_ENABLED=no",
    "SPARK_LOCAL_STORAGE_ENCRYPTION_ENABLED=no",
    "SPARK_SSL_ENABLED=no",
    "SPARK_WORKER_WEBUI_PORT=${8081 + count.index}",
    # Intégration HDFS
    "SPARK_HADOOP_fs_defaultFS=hdfs://${var.namenode_host}:9000",
  ]

  # Web UI de chaque worker (port dynamique)
  ports {
    internal = 8081 + count.index
    external = 8081 + count.index
  }

  networks_advanced {
    name = var.network_name
  }

  healthcheck {
    test         = ["CMD-SHELL", "curl -sf http://localhost:${8081 + count.index} || exit 1"]
    interval     = "30s"
    timeout      = "10s"
    retries      = 5
    start_period = "45s"
  }

  labels {
    label = "role"
    value = "spark-worker"
  }
  labels {
    label = "index"
    value = tostring(count.index + 1)
  }

  depends_on = [docker_container.spark_master]
}
