# EMR alerts SNS topic
resource "aws_sns_topic" "emr_alerts" {
  name = "${var.project_name}-emr-alerts"
  
  tags = var.tags
}

# IAM role for Step Functions
resource "aws_iam_role" "step_function_role" {
  name = "${var.project_name}-step-function-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "states.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

# Step Function policy for EMR and SNS
resource "aws_iam_role_policy" "step_function_policy" {
  name = "${var.project_name}-step-function-policy"
  role = aws_iam_role.step_function_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "elasticmapreduce:AddJobFlowSteps",
          "elasticmapreduce:DescribeStep",
          "elasticmapreduce:CancelSteps"
        ]
        Resource = aws_emr_cluster.analytics_cluster.arn
      },
      {
        Effect = "Allow"
        Action = [
          "sns:Publish"
        ]
        Resource = aws_sns_topic.emr_alerts.arn
      },
      {
        Effect = "Allow"
        Action = [
          "glue:StartJobRun",
          "glue:GetJobRun",
          "glue:GetJobRuns",
          "glue:BatchStopJobRun"
        ]
        Resource = "*"
      }
    ]
  })
}

# EMR Scheduled Task with Step Function
resource "aws_sfn_state_machine" "emr_workflow" {
  name     = "${var.project_name}-emr-workflow"
  role_arn = aws_iam_role.step_function_role.arn

  definition = <<EOF
{
  "Comment": "Daily EMR data processing workflow",
  "StartAt": "Start EMR Job",
  "States": {
    "Start EMR Job": {
      "Type": "Task",
      "Resource": "arn:aws:states:::elasticmapreduce:addStep.sync",
      "Parameters": {
        "ClusterId": "${aws_emr_cluster.analytics_cluster.id}",
        "Step": {
          "Name": "Transaction Data Processing",
          "ActionOnFailure": "CONTINUE",
          "HadoopJarStep": {
            "Jar": "command-runner.jar",
            "Args": [
              "spark-submit",
              "--class", "com.example.TransactionProcessor",
              "--master", "yarn",
              "--deploy-mode", "cluster",
              "s3://${aws_s3_bucket.emr_bucket.bucket}/jobs/transaction-processor.jar",
              "--input", "s3://${aws_s3_bucket.emr_bucket.bucket}/raw/transactions/",
              "--output", "s3://${aws_s3_bucket.emr_bucket.bucket}/processed/transactions/",
              "--date", "$.date"
            ]
          }
        }
      },
      "Next": "Data Processing Succeeded?"
    },
    "Data Processing Succeeded?": {
      "Type": "Choice",
      "Choices": [
        {
          "Variable": "$.status",
          "StringEquals": "COMPLETED",
          "Next": "Load To Redshift"
        }
      ],
      "Default": "Report Failure"
    },
    "Load To Redshift": {
      "Type": "Task",
      "Resource": "arn:aws:states:::glue:startJobRun.sync",
      "Parameters": {
        "JobName": "load-transactions-to-redshift"
      },
      "End": true
    },
    "Report Failure": {
      "Type": "Task",
      "Resource": "arn:aws:states:::sns:publish",
      "Parameters": {
        "TopicArn": "${aws_sns_topic.emr_alerts.arn}",
        "Message": {
          "JobId.$": "$.jobId",
          "ErrorMessage.$": "$.error"
        }
      },
      "End": true
    }
  }
}
EOF

  tags = var.tags
  
  depends_on = [
    aws_iam_role_policy.step_function_policy
  ]
}

# IAM role for CloudWatch Events
resource "aws_iam_role" "cloudwatch_event_role" {
  name = "${var.project_name}-cloudwatch-event-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "events.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy" "cloudwatch_event_policy" {
  name = "${var.project_name}-cloudwatch-event-policy"
  role = aws_iam_role.cloudwatch_event_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = "states:StartExecution"
        Effect   = "Allow"
        Resource = aws_sfn_state_machine.emr_workflow.arn
      }
    ]
  })
}

# CloudWatch Event to trigger Step Function daily
resource "aws_cloudwatch_event_rule" "daily_etl" {
  name                = "${var.project_name}-daily-etl"
  description         = "Triggers daily ETL job"
  schedule_expression = "cron(0 1 * * ? *)"  # 1 AM UTC daily
  
  tags = var.tags
}

resource "aws_cloudwatch_event_target" "daily_etl" {
  rule      = aws_cloudwatch_event_rule.daily_etl.name
  target_id = "TriggerStepFunction"
  arn       = aws_sfn_state_machine.emr_workflow.arn
  role_arn  = aws_iam_role.cloudwatch_event_role.arn

  input = jsonencode({
    date = "$(date +%Y-%m-%d)"
  })
}