from delta import configure_spark_with_delta_pip
from pyspark.sql import SparkSession
import pandas as pd

builder = SparkSession.builder     .appName("DeltaIngest")     .config("spark.sql.extensions", "io.delta.sql.DeltaSparkSessionExtension")     .config("spark.sql.catalog.spark_catalog", "org.apache.spark.sql.delta.catalog.DeltaCatalog")

spark = configure_spark_with_delta_pip(builder).getOrCreate()

df = spark.createDataFrame(pd.DataFrame({
    "id": [1, 2, 3],
    "value": ["a", "b", "c"]
}))

df.write.format("delta").mode("overwrite").save("/tmp/delta-table")
print("Delta table written at /tmp/delta-table")

spark.read.format("delta").load("/tmp/delta-table").show()
