variable "aws_region" {
  description = "AWS region for the infrastructure"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "ecommerce-analytics"
}

variable "environment" {
  description = "Deployment environment (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "emr_release" {
  description = "EMR release version"
  type        = string
  default     = "emr-6.9.0"
}

variable "master_instance_type" {
  description = "EC2 instance type for the master node"
  type        = string
  default     = "m5.xlarge"
}

variable "core_instance_type" {
  description = "EC2 instance type for core nodes"
  type        = string
  default     = "m5.2xlarge"
}

variable "core_instance_count" {
  description = "Number of EC2 core instances"
  type        = number
  default     = 3
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default     = {
    Project     = "ecommerce-analytics"
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}