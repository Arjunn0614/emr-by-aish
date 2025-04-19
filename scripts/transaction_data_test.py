#!/usr/bin/env python3
from pyspark.sql import SparkSession
import sys

def main():
    print("Starting transaction data test")
    
    # Initialize Spark
    spark = SparkSession.builder \
        .appName("Transaction Data Test") \
        .getOrCreate()
    
    print("Spark session created")
    
    # Define input path
    input_path = "s3://ecommerce-analytics-emr-data-prod/raw/transactions/"
    date = "2025-04-19"
    full_path = f"{input_path}/dt={date}/transactions_{date}.csv"
    
    print(f"Attempting to read from: {full_path}")
    
    try:
        df = spark.read \
            .option("header", "true") \
            .option("inferSchema", "true") \
            .option("mode", "PERMISSIVE") \
            .option("quote", "\"") \
            .option("escape", "\"") \
            .csv(full_path)
        
        print(f"Successfully read {df.count()} rows")
        print("Schema:")
        df.printSchema()
        print("Sample data:")
        df.show(5, truncate=False)
        
        print("Performing simple transformation")
        transformed_df = df.withColumn("price_times_quantity", 
                                      df["price"].cast("double") * df["quantity"].cast("int"))
        
        print("Transformed data sample:")
        transformed_df.select("product_name", "price", "quantity", "price_times_quantity").show(5)
        
    except Exception as e:
        print(f"Error processing transactions: {str(e)}")
        import traceback
        traceback.print_exc()
    
    print("Test complete")
    spark.stop()

if __name__ == "__main__":
    main()