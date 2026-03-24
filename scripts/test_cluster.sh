#!/bin/bash
# ─────────────────────────────────────────────────────────────
# scripts/test_cluster.sh
# Vérifie la santé complète du cluster Big Data
# Usage : ./scripts/test_cluster.sh [PREFIX]
# ─────────────────────────────────────────────────────────────

set -uo pipefail

PREFIX=${1:-"mini-bigdata-dev"}
NAMENODE="${PREFIX}-namenode"
SPARK_MASTER="${PREFIX}-spark-master"

PASS=0
FAIL=0

# ── Fonctions utilitaires ─────────────────────────────────────
ok()   { echo "  ✅ $1"; PASS=$((PASS+1)); }
fail() { echo "  ❌ $1"; FAIL=$((FAIL+1)); }
info() { echo "  ℹ️  $1"; }
sep()  { echo ""; echo "── $1 ──────────────────────────────────"; }

echo "============================================"
echo "  TEST DE SANTÉ — Cluster : ${PREFIX}"
echo "============================================"

# ── Test 1 : Conteneurs en cours d'exécution ─────────────────
sep "1. Conteneurs Docker"

CONTAINERS=(
  "${NAMENODE}"
  "${PREFIX}-datanode-1"
  "${PREFIX}-datanode-2"
  "${SPARK_MASTER}"
  "${PREFIX}-spark-worker-1"
  "${PREFIX}-spark-worker-2"
  "${PREFIX}-spark-worker-3"
)

for C in "${CONTAINERS[@]}"; do
  STATUS=$(docker inspect --format='{{.State.Status}}' "${C}" 2>/dev/null || echo "absent")
  if [ "${STATUS}" = "running" ]; then
    ok "${C} → running"
  else
    fail "${C} → ${STATUS}"
  fi
done

# ── Test 2 : Réseau Docker ────────────────────────────────────
sep "2. Réseau Docker"

NETWORK="${PREFIX}-net"
if docker network inspect "${NETWORK}" > /dev/null 2>&1; then
  ok "Réseau '${NETWORK}' existe"
  CONTAINER_COUNT=$(docker network inspect "${NETWORK}" --format='{{len .Containers}}')
  info "${CONTAINER_COUNT} conteneurs connectés au réseau"
else
  fail "Réseau '${NETWORK}' introuvable"
fi

# ── Test 3 : HDFS Web UI ──────────────────────────────────────
sep "3. HDFS — Web UI"

if curl -sf http://localhost:9870/jmx > /dev/null 2>&1; then
  ok "NameNode Web UI accessible (port 9870)"
  # Récupérer des métriques
  LIVE_NODES=$(curl -s http://localhost:9870/jmx?qry=Hadoop:service=NameNode,name=FSNamesystem \
    | python3 -c "import sys,json; d=json.load(sys.stdin); \
      [print(x['value']) for x in d.get('beans',[{}])[0].get('modelerType','') \
      and d['beans'] if x.get('name','').endswith('FSNamesystem')]" 2>/dev/null || echo "N/A")
  info "URL : http://localhost:9870"
else
  fail "NameNode Web UI inaccessible (port 9870)"
fi

# ── Test 4 : HDFS opérations ─────────────────────────────────
sep "4. HDFS — Opérations"

# Test mkdir
if docker exec "${NAMENODE}" hdfs dfs -mkdir -p /test_health > /dev/null 2>&1; then
  ok "hdfs dfs -mkdir fonctionne"
else
  fail "hdfs dfs -mkdir échoue"
fi

# Test écriture
echo "health_check_$(date +%s)" | docker exec -i "${NAMENODE}" hdfs dfs -put - /test_health/check.txt > /dev/null 2>&1
if docker exec "${NAMENODE}" hdfs dfs -test -f /test_health/check.txt 2>/dev/null; then
  ok "hdfs dfs -put fonctionne (écriture)"
else
  fail "hdfs dfs -put échoue (écriture)"
fi

# Test lecture
if docker exec "${NAMENODE}" hdfs dfs -cat /test_health/check.txt > /dev/null 2>&1; then
  ok "hdfs dfs -cat fonctionne (lecture)"
else
  fail "hdfs dfs -cat échoue (lecture)"
fi

# Nettoyage
docker exec "${NAMENODE}" hdfs dfs -rm -r /test_health > /dev/null 2>&1 || true

# Rapport DataNodes
LIVE=$(docker exec "${NAMENODE}" hdfs dfsadmin -report 2>/dev/null | grep "Live datanodes" | awk '{print $3}' | tr -d '(' || echo "?")
info "DataNodes actifs : ${LIVE}"

# ── Test 5 : Spark Master Web UI ─────────────────────────────
sep "5. Spark — Master Web UI"

if curl -sf http://localhost:8080 > /dev/null 2>&1; then
  ok "Spark Master Web UI accessible (port 8080)"
  info "URL : http://localhost:8080"
else
  fail "Spark Master Web UI inaccessible (port 8080)"
fi

# ── Test 6 : Spark Workers Web UI ────────────────────────────
sep "6. Spark — Workers Web UI"

for PORT in 8081 8082 8083; do
  if curl -sf http://localhost:${PORT} > /dev/null 2>&1; then
    ok "Spark Worker UI accessible (port ${PORT})"
  else
    fail "Spark Worker UI inaccessible (port ${PORT})"
  fi
done

# ── Test 7 : Job Spark Pi ─────────────────────────────────────
sep "7. Spark — Job Pi (test fonctionnel)"

RESULT=$(docker exec "${SPARK_MASTER}" spark-submit \
  --master "spark://${SPARK_MASTER}:7077" \
  --class org.apache.spark.examples.SparkPi \
  /opt/bitnami/spark/examples/jars/spark-examples_*.jar \
  5 2>&1 | grep "Pi is roughly" || echo "")

if [ -n "${RESULT}" ]; then
  ok "Job Spark Pi : ${RESULT}"
else
  fail "Job Spark Pi échoué ou résultat introuvable"
fi

# ── Rapport final ─────────────────────────────────────────────
echo ""
echo "============================================"
echo "  RÉSUMÉ"
echo "============================================"
echo "  Tests réussis  : ${PASS}"
echo "  Tests échoués  : ${FAIL}"
echo ""

if [ "${FAIL}" -eq 0 ]; then
  echo "  🎉 Cluster entièrement opérationnel !"
  exit 0
else
  echo "  ⚠️  ${FAIL} test(s) échoué(s) — vérifier les logs"
  echo "     docker logs ${NAMENODE}"
  echo "     docker logs ${SPARK_MASTER}"
  exit 1
fi
