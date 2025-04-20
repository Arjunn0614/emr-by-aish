# EMR Transaction Processing Debugging Scripts

This document provides instructions for running the diagnostic scripts used to troubleshoot the e-commerce transaction processing pipeline on AWS EMR.

## Minimal Test

Tests basic EMR and Spark functionality to ensure the environment is working properly.

# Add Data to S3 Bucket
aws s3 cp transactions_2025-04-19.csv s3://ecommerce-analytics-emr-data-prod/raw/transactions/dt=2025-04-19 --profile edii-ai-bot-1

```bash
# Upload the minimal test script
aws s3 cp scripts/minimal_test.py s3://ecommerce-analytics-emr-data-prod/jobs/minimal_test.py --profile edii-ai-bot-1

# Submit the job to EMR
aws emr add-steps \
  --cluster-id j-1R5WJQA1IDAUU \
  --steps 'Type=Spark,Name="Minimal Test",ActionOnFailure=CONTINUE,Args=[--deploy-mode,cluster,s3://ecommerce-analytics-emr-data-prod/jobs/minimal_test.py]' \
  --profile edii-ai-bot-1

# Check job status
aws emr describe-step \
  --cluster-id j-1R5WJQA1IDAUU \
  --step-id s-02869213D5GVZLR3OX7A \
  --profile edii-ai-bot-1
```

## Transaction Data Test

Tests reading and basic processing of transaction data to ensure data access and transformations work correctly.

```bash
# Upload the transaction data test script
aws s3 cp scripts/transaction_data_test.py s3://ecommerce-analytics-emr-data-prod/jobs/transaction_data_test.py --profile edii-ai-bot-1

# Submit the job to EMR
aws emr add-steps \
  --cluster-id j-1R5WJQA1IDAUU \
  --steps 'Type=Spark,Name="Transaction Data Test",ActionOnFailure=CONTINUE,Args=[--deploy-mode,cluster,s3://ecommerce-analytics-emr-data-prod/jobs/transaction_data_test.py]' \
  --profile edii-ai-bot-1

# Check job status
aws emr describe-step \
  --cluster-id j-1R5WJQA1IDAUU \
  --step-id s-06464341Y9P8AAJRKDVB \
  --profile edii-ai-bot-1
```

## Hive Tables Test

Tests Hive table creation functionality to ensure the pipeline can create tables properly.

```bash
# Upload the Hive tables test script
aws s3 cp scripts/hive_tables.py s3://ecommerce-analytics-emr-data-prod/jobs/hive_tables.py --profile edii-ai-bot-1

# Submit the job to EMR
aws emr add-steps \
  --cluster-id j-1R5WJQA1IDAUU \
  --steps 'Type=Spark,Name="Hive Tables Test",ActionOnFailure=CONTINUE,Args=[--deploy-mode,cluster,s3://ecommerce-analytics-emr-data-prod/jobs/hive_tables.py]' \
  --profile edii-ai-bot-1

# Check job status
aws emr describe-step \
  --cluster-id j-1R5WJQA1IDAUU \
  --step-id s-06500083VFY05AEBWTAB \
  --profile edii-ai-bot-1
```

These scripts help isolate and troubleshoot specific components of the transaction processing pipeline. If all of these tests pass but the main pipeline is failing, you should examine resource constraints or integration issues between components.