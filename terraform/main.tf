# ─────────────────────────────────────────────────────────────
# main.tf — Assemblage du cluster Big Data
# Modules : network → hdfs → spark
# ─────────────────────────────────────────────────────────────

locals {
  prefix = "${var.project}-${var.env}"

  common_labels = {
    project   = var.project
    env       = var.env
    managedby = "terraform"
  }
}

# ── 1. Réseau Docker partagé ──────────────────────────────────
module "network" {
  source = "./modules/network"

  network_name = "${local.prefix}-net"
  labels       = local.common_labels
}

# ── 2. Cluster HDFS ──────────────────────────────────────────
module "hdfs" {
  source = "./modules/hdfs"

  prefix          = local.prefix
  network_name    = module.network.network_name
  datanode_count  = var.hdfs_datanode_count
  namenode_port   = var.hdfs_namenode_port
  rpc_port        = var.hdfs_rpc_port
  hdfs_image      = var.hdfs_image
  labels          = local.common_labels
}

# ── 3. Cluster Spark ─────────────────────────────────────────
module "spark" {
  source = "./modules/spark"

  prefix           = local.prefix
  network_name     = module.network.network_name
  worker_count     = var.spark_worker_count
  master_ui_port   = var.spark_master_ui_port
  master_port      = var.spark_master_port
  spark_image      = var.spark_image
  namenode_host    = module.hdfs.namenode_hostname
  labels           = local.common_labels

  depends_on = [module.hdfs]
}
