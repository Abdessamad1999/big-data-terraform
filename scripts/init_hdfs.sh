#!/bin/bash
# ─────────────────────────────────────────────────────────────
# scripts/init_hdfs.sh
# Initialise la structure de répertoires dans HDFS
# Usage : ./scripts/init_hdfs.sh [PREFIX]
# ─────────────────────────────────────────────────────────────

set -euo pipefail

PREFIX=${1:-"mini-bigdata-dev"}
NAMENODE="${PREFIX}-namenode"

echo "============================================"
echo "  Initialisation HDFS — Cluster : ${PREFIX}"
echo "============================================"

# Fonction d'attente du NameNode
wait_for_namenode() {
  echo "⏳ Attente du NameNode..."
  for i in $(seq 1 20); do
    if docker exec "${NAMENODE}" hdfs dfs -ls / > /dev/null 2>&1; then
      echo "✅ NameNode prêt (tentative ${i}/20)"
      return 0
    fi
    echo "   Tentative ${i}/20 — 10s..."
    sleep 10
  done
  echo "❌ NameNode non disponible après 200s"
  exit 1
}

# Attendre que le NameNode soit prêt
wait_for_namenode

echo ""
echo "📁 Création de la structure HDFS..."

# Répertoires principaux
DIRS=(
  "/user"
  "/user/hadoop"
  "/data"
  "/data/raw"
  "/data/processed"
  "/data/output"
  "/spark-logs"
  "/tmp"
)

for DIR in "${DIRS[@]}"; do
  if docker exec "${NAMENODE}" hdfs dfs -test -d "${DIR}" 2>/dev/null; then
    echo "  ↳ ${DIR} (déjà existant)"
  else
    docker exec "${NAMENODE}" hdfs dfs -mkdir -p "${DIR}"
    echo "  ✅ ${DIR} créé"
  fi
done

echo ""
echo "📋 Permissions..."
docker exec "${NAMENODE}" hdfs dfs -chmod 777 /tmp
docker exec "${NAMENODE}" hdfs dfs -chmod 777 /user
docker exec "${NAMENODE}" hdfs dfs -chmod 755 /data
echo "  ✅ Permissions appliquées"

echo ""
echo "📊 Copie des données de test vers HDFS..."
if [ -f "data/sample.csv" ]; then
  docker cp data/sample.csv "${NAMENODE}:/tmp/sample.csv"
  docker exec "${NAMENODE}" hdfs dfs -put -f /tmp/sample.csv /data/raw/
  echo "  ✅ sample.csv copié dans /data/raw/"
fi

echo ""
echo "📄 Structure HDFS finale :"
docker exec "${NAMENODE}" hdfs dfs -ls -R / 2>/dev/null | head -30

echo ""
echo "📊 Rapport du cluster :"
docker exec "${NAMENODE}" hdfs dfsadmin -report 2>/dev/null | head -25

echo ""
echo "✅ Initialisation HDFS terminée !"
