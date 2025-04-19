# S3 bucket for EMR logs and data
resource "aws_s3_bucket" "emr_bucket" {
  bucket = "${var.project_name}-emr-data-${var.environment}"
  
  tags = var.tags
}

resource "aws_s3_bucket_ownership_controls" "emr_bucket" {
  bucket = aws_s3_bucket.emr_bucket.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_acl" "emr_bucket_acl" {
  depends_on = [aws_s3_bucket_ownership_controls.emr_bucket]
  bucket = aws_s3_bucket.emr_bucket.id
  acl    = "private"
}

# EMR Security Configuration
resource "aws_security_group" "emr_master" {
  name        = "${var.project_name}-emr-master"
  description = "Security group for EMR master"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
    description = "SSH access from VPC"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = var.tags
}

resource "aws_security_group" "emr_slave" {
  name        = "${var.project_name}-emr-slave"
  description = "Security group for EMR slave"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
    description = "SSH access from VPC"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = var.tags
}

resource "aws_security_group" "emr_service" {
  name        = "${var.project_name}-emr-service"
  description = "Security group for EMR service access"
  vpc_id      = aws_vpc.main.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = var.tags
}

# Add specific rules to allow communication between master and slaves
resource "aws_security_group_rule" "master_to_slave" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 65535
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.emr_master.id
  security_group_id        = aws_security_group.emr_slave.id
}

resource "aws_security_group_rule" "slave_to_master" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 65535
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.emr_slave.id
  security_group_id        = aws_security_group.emr_master.id
}

resource "aws_security_group_rule" "master_self_reference" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 65535
  protocol                 = "tcp"
  self                     = true
  security_group_id        = aws_security_group.emr_master.id
}

resource "aws_security_group_rule" "slave_self_reference" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 65535
  protocol                 = "tcp"
  self                     = true
  security_group_id        = aws_security_group.emr_slave.id
}

# IAM roles for EMR
resource "aws_iam_role" "emr_service_role" {
  name = "${var.project_name}-emr-service-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "elasticmapreduce.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "emr_service_role" {
  role       = aws_iam_role.emr_service_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonElasticMapReduceRole"
}

resource "aws_iam_role" "emr_ec2_instance_profile" {
  name = "${var.project_name}-emr-ec2-profile"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "emr_ec2_instance_profile" {
  role       = aws_iam_role.emr_ec2_instance_profile.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonElasticMapReduceforEC2Role"
}

# Add S3 access policy for EMR
resource "aws_iam_role_policy" "emr_s3_access" {
  name = "S3Access"
  role = aws_iam_role.emr_ec2_instance_profile.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          "${aws_s3_bucket.emr_bucket.arn}",
          "${aws_s3_bucket.emr_bucket.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_iam_instance_profile" "emr_ec2_instance_profile" {
  name = "${var.project_name}-emr-instance-profile"
  role = aws_iam_role.emr_ec2_instance_profile.name
}

# Upload the bootstrap script to S3
resource "aws_s3_object" "bootstrap_script" {
  bucket = aws_s3_bucket.emr_bucket.bucket
  key    = "bootstrap/install-python-packages.sh"
  content = <<EOF
#!/bin/bash

# Install Python packages for all nodes in the cluster
sudo pip3 install pandas numpy scikit-learn boto3 plotly pyarrow fastparquet

# Create directory for custom Python modules
sudo mkdir -p /usr/local/lib/python3.8/site-packages/custom_modules
sudo chmod 755 /usr/local/lib/python3.8/site-packages/custom_modules

# Log completion
echo "Bootstrap action completed"
EOF
  content_type = "text/x-sh"

  depends_on = [aws_s3_bucket.emr_bucket]
}

# EMR Cluster
resource "aws_emr_cluster" "analytics_cluster" {
  name          = "${var.project_name}-emr-cluster"
  release_label = var.emr_release
  applications  = ["Spark", "Hive", "Presto", "Hadoop"]
  
  termination_protection            = false
  keep_job_flow_alive_when_no_steps = true
  
  ec2_attributes {
    subnet_id                         = aws_subnet.private_1.id
    emr_managed_master_security_group = aws_security_group.emr_master.id
    emr_managed_slave_security_group  = aws_security_group.emr_slave.id
    service_access_security_group     = aws_security_group.emr_service.id
    instance_profile                  = aws_iam_instance_profile.emr_ec2_instance_profile.arn
  }

  master_instance_group {
    instance_type = var.master_instance_type
  }

  core_instance_group {
    instance_type  = var.core_instance_type
    instance_count = var.core_instance_count
    
    ebs_config {
      size                 = "100"
      type                 = "gp3"
      volumes_per_instance = 1
    }
  }

  ebs_root_volume_size = 100

  service_role = aws_iam_role.emr_service_role.arn
  
  log_uri = "s3://${aws_s3_bucket.emr_bucket.bucket}/logs/"

  bootstrap_action {
    path = "s3://${aws_s3_bucket.emr_bucket.bucket}/bootstrap/install-python-packages.sh"
    name = "Install Python packages"
  }

  configurations_json = <<EOF
[
  {
    "Classification": "spark",
    "Properties": {
      "maximizeResourceAllocation": "true"
    }
  },
  {
    "Classification": "spark-defaults",
    "Properties": {
      "spark.dynamicAllocation.enabled": "true",
      "spark.executor.instances": "0",
      "spark.executor.memory": "8G"
    }
  },
  {
    "Classification": "hive-site",
    "Properties": {
      "hive.metastore.client.factory.class": "com.amazonaws.glue.catalog.metastore.AWSGlueDataCatalogHiveClientFactory"
    }
  }
]
EOF

  lifecycle {
    ignore_changes = [step]
  }

  depends_on = [
    aws_route_table_association.private_1,
    aws_nat_gateway.main,
    aws_s3_object.bootstrap_script,
    aws_vpc_endpoint.s3
  ]
}