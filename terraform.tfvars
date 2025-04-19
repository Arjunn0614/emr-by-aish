aws_region = "us-east-1"
project_name = "ecommerce-analytics"
environment = "prod"
emr_release = "emr-6.10.0"
master_instance_type = "m5.xlarge"
core_instance_type = "m5.2xlarge"
core_instance_count = 4
tags = {
  Project = "ecommerce-analytics"
  Environment = "prod"
  Department = "data-engineering"
  Owner = "data-platform-team"
  CostCenter = "12345"
  ManagedBy = "terraform"
}