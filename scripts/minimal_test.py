#!/usr/bin/env python3
from pyspark.sql import SparkSession
import sys

def main():
    print("Starting minimal test")
    
    # Initialize Spark
    spark = SparkSession.builder \
        .appName("Minimal Test") \
        .getOrCreate()
    
    print("Spark session created")
    
    test_df = spark.createDataFrame([("test",)], ["col1"])
    print(f"Created test dataframe with {test_df.count()} rows")
    
    input_path = "s3://ecommerce-analytics-emr-data-prod/raw/transactions/dt=2025-04-19"
    print(f"Attempting to access {input_path}")
    
    try:
        files = spark._jsc.textFile(input_path).take(1)
        print(f"Successfully accessed the path: {files}")
    except Exception as e:
        print(f"Error accessing path: {str(e)}")
    
    print("Test complete")
    spark.stop()

if __name__ == "__main__":
    main()