output "emr_cluster_id" {
  description = "ID of the EMR cluster"
  value       = aws_emr_cluster.analytics_cluster.id
}

output "emr_cluster_name" {
  description = "Name of the EMR cluster"
  value       = aws_emr_cluster.analytics_cluster.name
}

output "emr_master_public_dns" {
  description = "Public DNS of the EMR master node"
  value       = aws_emr_cluster.analytics_cluster.master_public_dns
}

output "emr_master_security_group_id" {
  description = "ID of the EMR master security group"
  value       = aws_security_group.emr_master.id
}

output "s3_bucket_name" {
  description = "Name of the S3 bucket for EMR data"
  value       = aws_s3_bucket.emr_bucket.bucket
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket for EMR data"
  value       = aws_s3_bucket.emr_bucket.arn
}

output "vpc_id" {
  description = "ID of the VPC where EMR is deployed"
  value       = aws_vpc.main.id
}

output "private_subnets" {
  description = "Private subnets in the VPC"
  value       = [aws_subnet.private_1.id, aws_subnet.private_2.id, aws_subnet.private_3.id]
}

output "public_subnets" {
  description = "Public subnets in the VPC"
  value       = [aws_subnet.public_1.id, aws_subnet.public_2.id, aws_subnet.public_3.id]
}

output "step_function_arn" {
  description = "ARN of the Step Function workflow"
  value       = aws_sfn_state_machine.emr_workflow.arn
}

output "sns_topic_arn" {
  description = "ARN of the SNS topic for EMR alerts"
  value       = aws_sns_topic.emr_alerts.arn
}

output "cloudwatch_event_rule_arn" {
  description = "ARN of the CloudWatch Event Rule"
  value       = aws_cloudwatch_event_rule.daily_etl.arn
}

output "nat_gateway_ip" {
  description = "Elastic IP address of the NAT Gateway"
  value       = aws_eip.nat.public_ip
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.main.id
}