"""
spark_jobs/wordcount.py
─────────────────────────────────────────────────────────────
Job PySpark de validation du cluster.
Lit un fichier depuis HDFS, compte les mots, écrit le résultat.

Usage (depuis le Spark Master) :
  spark-submit \
    --master spark://mini-bigdata-dev-spark-master:7077 \
    spark_jobs/wordcount.py \
    hdfs://mini-bigdata-dev-namenode:9000/data/raw/sample.csv \
    hdfs://mini-bigdata-dev-namenode:9000/data/output/wordcount
─────────────────────────────────────────────────────────────
"""

import sys
from pyspark.sql import SparkSession
from pyspark.sql.functions import (
    explode, split, lower, col, regexp_replace,
    count, desc
)


def main():
    # ── Paramètres ────────────────────────────────────────────
    if len(sys.argv) >= 3:
        input_path  = sys.argv[1]
        output_path = sys.argv[2]
    else:
        # Valeurs par défaut pour les tests locaux
        input_path  = "hdfs://mini-bigdata-dev-namenode:9000/data/raw/sample.csv"
        output_path = "hdfs://mini-bigdata-dev-namenode:9000/data/output/wordcount"

    print(f"📂 Input  : {input_path}")
    print(f"📂 Output : {output_path}")

    # ── SparkSession ──────────────────────────────────────────
    spark = (
        SparkSession.builder
        .appName("WordCount — Mini BigData Cluster")
        .config("spark.sql.shuffle.partitions", "4")
        .getOrCreate()
    )
    spark.sparkContext.setLogLevel("WARN")

    print("✅ SparkSession créée")
    print(f"   Master  : {spark.sparkContext.master}")
    print(f"   App ID  : {spark.sparkContext.applicationId}")

    # ── Lecture du fichier ────────────────────────────────────
    print(f"\n📖 Lecture de : {input_path}")
    df = spark.read.option("header", "true").csv(input_path)
    total_rows = df.count()
    print(f"   Lignes lues : {total_rows}")
    df.printSchema()

    # ── Traitement : Word Count ───────────────────────────────
    print("\n⚙️  Traitement Word Count...")

    # Concaténer toutes les colonnes en un seul texte
    from pyspark.sql.functions import concat_ws
    text_df = df.select(concat_ws(" ", *df.columns).alias("text"))

    # Tokeniser, nettoyer et compter
    words_df = (
        text_df
        .select(
            explode(
                split(
                    lower(regexp_replace(col("text"), "[^a-zA-Z0-9àâäéèêëîïôùûüç\\s]", "")),
                    "\\s+"
                )
            ).alias("word")
        )
        .filter(col("word") != "")
        .filter(col("word").rlike("[a-zA-Z]{2,}"))  # Mots de 2+ lettres
        .groupBy("word")
        .agg(count("*").alias("count"))
        .orderBy(desc("count"))
    )

    # Afficher le Top 20
    print("\n🏆 Top 20 mots les plus fréquents :")
    words_df.show(20, truncate=False)

    # ── Écriture du résultat dans HDFS ─────────────────────────
    print(f"\n💾 Écriture vers : {output_path}")
    (
        words_df
        .coalesce(1)  # Fusionner en 1 seul fichier CSV
        .write
        .mode("overwrite")
        .option("header", "true")
        .csv(output_path)
    )

    print(f"✅ Résultat écrit : {output_path}")

    # ── Statistiques finales ──────────────────────────────────
    total_words  = words_df.agg({"count": "sum"}).collect()[0][0]
    unique_words = words_df.count()

    print("\n📊 Statistiques :")
    print(f"   Lignes traitées  : {total_rows}")
    print(f"   Mots total       : {total_words}")
    print(f"   Mots uniques     : {unique_words}")

    spark.stop()
    print("\n✅ Job WordCount terminé avec succès !")


if __name__ == "__main__":
    main()
