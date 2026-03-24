# Mini-Projet Big Data — Terraform + CI/CD

> **Cluster HDFS + Spark** provisionné par **Terraform** et automatisé par **GitHub Actions**

## Architecture

```
Docker Network : mini-bigdata-dev-net (172.28.0.0/16)
│
├── HDFS NameNode        → http://localhost:9870  (Web UI)
│                          hdfs://localhost:9000   (RPC)
├── HDFS DataNode-1      → interne uniquement
├── HDFS DataNode-2      → interne uniquement
│
├── Spark Master         → http://localhost:8080  (Web UI)
│                          spark://localhost:7077  (API)
├── Spark Worker-1       → http://localhost:8081
├── Spark Worker-2       → http://localhost:8082
└── Spark Worker-3       → http://localhost:8083
```

## Prérequis

| Outil | Version minimale |
|-------|-----------------|
| Docker | 24.x |
| Terraform | >= 1.6.0 |
| Git | 2.x |

## Démarrage rapide

### 1. Cloner le projet
```bash
git clone https://github.com/<votre-org>/mini-bigdata-terraform.git
cd mini-bigdata-terraform
```

### 2. Déployer avec Terraform
```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### 3. Initialiser HDFS
```bash
chmod +x scripts/init_hdfs.sh
./scripts/init_hdfs.sh mini-bigdata-dev
```

### 4. Vérifier le cluster
```bash
chmod +x scripts/test_cluster.sh
./scripts/test_cluster.sh mini-bigdata-dev
```

### 5. Soumettre le job WordCount
```bash
docker exec mini-bigdata-dev-spark-master \
  spark-submit \
  --master spark://mini-bigdata-dev-spark-master:7077 \
  /spark_jobs/wordcount.py \
  hdfs://mini-bigdata-dev-namenode:9000/data/raw/sample.csv \
  hdfs://mini-bigdata-dev-namenode:9000/data/output/wordcount
```

### 6. Détruire le cluster
```bash
cd terraform
terraform destroy
```

## Structure du projet

```
mini-bigdata-terraform/
├── .github/workflows/
│   ├── terraform-plan.yml    # CI : plan sur chaque push/PR
│   └── terraform-apply.yml   # CD : apply sur merge main
├── terraform/
│   ├── main.tf               # Assemblage des modules
│   ├── variables.tf          # Paramètres
│   ├── outputs.tf            # Sorties
│   ├── providers.tf          # Provider Docker
│   ├── terraform.tfvars      # Valeurs par défaut
│   └── modules/
│       ├── network/          # Réseau Docker
│       ├── hdfs/             # NameNode + DataNodes
│       └── spark/            # Master + Workers
├── scripts/
│   ├── init_hdfs.sh          # Création structure HDFS
│   └── test_cluster.sh       # Tests de santé
├── spark_jobs/
│   └── wordcount.py          # Job PySpark de validation
├── data/
│   └── sample.csv            # Données de test (villes Maroc)
└── README.md
```

## Pipeline CI/CD

| Événement | Workflow | Actions |
|-----------|----------|---------|
| Push sur toute branche | `terraform-plan.yml` | fmt → validate → plan |
| Pull Request vers main | `terraform-plan.yml` | plan affiché dans la PR |
| Merge vers main | `terraform-apply.yml` | apply → health-check |

## Personnalisation

Modifier `terraform/terraform.tfvars` :
```hcl
hdfs_datanode_count = 2   # Augmenter pour plus de stockage
spark_worker_count  = 3   # Augmenter pour plus de puissance
```

## Accès aux interfaces Web

| Service | URL |
|---------|-----|
| HDFS NameNode UI | http://localhost:9870 |
| Spark Master UI | http://localhost:8080 |
| Spark Worker 1 | http://localhost:8081 |
| Spark Worker 2 | http://localhost:8082 |
| Spark Worker 3 | http://localhost:8083 |

## Commandes utiles

```bash
# État du cluster
docker ps --format "table {{.Names}}\t{{.Status}}"

# Logs NameNode
docker logs mini-bigdata-dev-namenode -f

# Logs Spark Master
docker logs mini-bigdata-dev-spark-master -f

# Shell dans le NameNode
docker exec -it mini-bigdata-dev-namenode bash

# Rapport HDFS
docker exec mini-bigdata-dev-namenode hdfs dfsadmin -report

# Shell dans le Spark Master
docker exec -it mini-bigdata-dev-spark-master bash
```

---
**OFPPT — Filière Big Data | Module Automatisation des tâches de déploiement**
