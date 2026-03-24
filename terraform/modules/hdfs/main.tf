# ─────────────────────────────────────────────────────────────
# modules/hdfs/main.tf
# Déploie : 1 NameNode + N DataNodes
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
  namenode_name = "${var.prefix}-namenode"
}

# ── Pull de l'image HDFS ─────────────────────────────────────
resource "docker_image" "hadoop" {
  name         = var.hdfs_image
  keep_locally = true
}

# ── NameNode ─────────────────────────────────────────────────
resource "docker_container" "namenode" {
  name  = local.namenode_name
  image = docker_image.hadoop.image_id

  restart = "unless-stopped"

  # Variables d'environnement Hadoop
  env = [
    "HADOOP_HOME=/opt/hadoop",
    "CLUSTER_NAME=${var.prefix}",
    "CORE_CONF_fs_defaultFS=hdfs://${local.namenode_name}:9000",
    "CORE_CONF_hadoop_http_staticuser_user=root",
    "HDFS_CONF_dfs_namenode_name_dir=file:///hadoop/dfs/name",
    "HDFS_CONF_dfs_replication=${var.datanode_count}",
    "HDFS_CONF_dfs_permissions_enabled=false",
    "HDFS_CONF_dfs_namenode_datanode_registration_ip___hostname___check=false",
    "MULTIHOMED_NETWORK=1",
  ]

  # Port Web UI (accessible depuis l'hôte)
  ports {
    internal = 9870
    external = var.namenode_port
  }

  # Port RPC (accessible depuis l'hôte)
  ports {
    internal = 9000
    external = var.rpc_port
  }

  # Commande de démarrage : formater le NameNode puis démarrer
  command = [
    "/bin/bash", "-c",
    "hdfs namenode -format -force && hdfs namenode"
  ]

  # Volume pour persistance des métadonnées
  volumes {
    container_path = "/hadoop/dfs/name"
    volume_name    = docker_volume.namenode_data.name
  }

  # Connexion au réseau Docker
  networks_advanced {
    name = var.network_name
  }

  # Health check
  healthcheck {
    test         = ["CMD-SHELL", "curl -sf http://localhost:9870/jmx || exit 1"]
    interval     = "30s"
    timeout      = "10s"
    retries      = 5
    start_period = "60s"
  }

  labels {
    label = "role"
    value = "namenode"
  }
  labels {
    label = "project"
    value = var.labels["project"]
  }
}

# ── Volume NameNode ───────────────────────────────────────────
resource "docker_volume" "namenode_data" {
  name = "${var.prefix}-namenode-data"

  labels {
    label = "project"
    value = var.labels["project"]
  }
}

# ── DataNodes (count) ─────────────────────────────────────────
resource "docker_container" "datanode" {
  count = var.datanode_count
  name  = "${var.prefix}-datanode-${count.index + 1}"
  image = docker_image.hadoop.image_id

  restart = "unless-stopped"

  env = [
    "HADOOP_HOME=/opt/hadoop",
    "CORE_CONF_fs_defaultFS=hdfs://${local.namenode_name}:9000",
    "CORE_CONF_hadoop_http_staticuser_user=root",
    "HDFS_CONF_dfs_datanode_data_dir=file:///hadoop/dfs/data",
    "HDFS_CONF_dfs_replication=${var.datanode_count}",
    "HDFS_CONF_dfs_permissions_enabled=false",
    "HDFS_CONF_dfs_namenode_datanode_registration_ip___hostname___check=false",
    "MULTIHOMED_NETWORK=1",
  ]

  # Commande : démarrer le DataNode
  command = ["hdfs", "datanode"]

  # Volume dédié par DataNode
  volumes {
    container_path = "/hadoop/dfs/data"
    volume_name    = docker_volume.datanode_data[count.index].name
  }

  networks_advanced {
    name = var.network_name
  }

  healthcheck {
    test         = ["CMD-SHELL", "curl -sf http://localhost:9864/jmx || exit 1"]
    interval     = "30s"
    timeout      = "10s"
    retries      = 5
    start_period = "60s"
  }

  labels {
    label = "role"
    value = "datanode"
  }
  labels {
    label = "index"
    value = tostring(count.index + 1)
  }

  depends_on = [docker_container.namenode]
}

# ── Volumes DataNodes ─────────────────────────────────────────
resource "docker_volume" "datanode_data" {
  count = var.datanode_count
  name  = "${var.prefix}-datanode-${count.index + 1}-data"

  labels {
    label = "project"
    value = var.labels["project"]
  }
}
