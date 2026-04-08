// ============================================================================
// IAM Roles, Policies & Instance Profiles
// ============================================================================

# ====== Prometheus IAM Role & Policy ======

resource "aws_iam_role" "prometheus" {
  name_prefix = "prometheus-"
  description = "IAM role for Prometheus to access CloudWatch and EC2"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })

  tags = {
    Name = "${var.environment}-prometheus-role"
  }
}

# IAM policy for Prometheus - CloudWatch and EC2 access
resource "aws_iam_policy" "prometheus" {
  name_prefix = "prometheus-"
  description = "Policy for Prometheus to scrape CloudWatch and EC2 metrics"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CloudWatchAccess"
        Effect = "Allow"
        Action = [
          "cloudwatch:GetMetricData",
          "cloudwatch:GetMetricStatistics",
          "cloudwatch:ListMetrics"
        ]
        Resource = "*"
      },
      {
        Sid    = "EC2Access"
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeInstanceStatus",
          "ec2:DescribeTags"
        ]
        Resource = "*"
      },
      {
        Sid    = "RDSAccess"
        Effect = "Allow"
        Action = [
          "rds:DescribeDBInstances",
          "rds:DescribeDBClusters"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Name = "${var.environment}-prometheus-policy"
  }
}

resource "aws_iam_role_policy_attachment" "prometheus" {
  role       = aws_iam_role.prometheus.name
  policy_arn = aws_iam_policy.prometheus.arn
}

# Instance profile for Prometheus
resource "aws_iam_instance_profile" "prometheus" {
  name_prefix = "prometheus-"
  role        = aws_iam_role.prometheus.name
}

# ====== Grafana IAM Role & Policy ======

resource "aws_iam_role" "grafana" {
  name_prefix = "grafana-"
  description = "IAM role for Grafana"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })

  tags = {
    Name = "${var.environment}-grafana-role"
  }
}

# Instance profile for Grafana
resource "aws_iam_instance_profile" "grafana" {
  name_prefix = "grafana-"
  role        = aws_iam_role.grafana.name
}

# ====== AlertManager IAM Role & Policy ======

resource "aws_iam_role" "alertmanager" {
  name_prefix = "alertmanager-"
  description = "IAM role for AlertManager"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })

  tags = {
    Name = "${var.environment}-alertmanager-role"
  }
}

# IAM policy for AlertManager - SNS access for notifications
resource "aws_iam_policy" "alertmanager" {
  name_prefix = "alertmanager-"
  description = "Policy for AlertManager to send SNS notifications"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "SNSPublish"
        Effect = "Allow"
        Action = [
          "sns:Publish"
        ]
        Resource = "arn:aws:sns:*:${data.aws_caller_identity.current.account_id}:*"
      }
    ]
  })

  tags = {
    Name = "${var.environment}-alertmanager-policy"
  }
}

resource "aws_iam_role_policy_attachment" "alertmanager" {
  role       = aws_iam_role.alertmanager.name
  policy_arn = aws_iam_policy.alertmanager.arn
}

# Instance profile for AlertManager
resource "aws_iam_instance_profile" "alertmanager" {
  name_prefix = "alertmanager-"
  role        = aws_iam_role.alertmanager.name
}

# ====== CloudWatch Logs IAM Policy (for all instances) ======

resource "aws_iam_policy" "cloudwatch_logs" {
  name_prefix = "monitoring-cloudwatch-logs-"
  description = "Policy for all monitoring instances to write logs to CloudWatch"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "arn:aws:logs:*:${data.aws_caller_identity.current.account_id}:log-group:/monitoring/*"
      }
    ]
  })

  tags = {
    Name = "${var.environment}-cloudwatch-logs-policy"
  }
}

# Attach CloudWatch logs policy to all roles
resource "aws_iam_role_policy_attachment" "cloudwatch_logs_prometheus" {
  role       = aws_iam_role.prometheus.name
  policy_arn = aws_iam_policy.cloudwatch_logs.arn
}

resource "aws_iam_role_policy_attachment" "cloudwatch_logs_grafana" {
  role       = aws_iam_role.grafana.name
  policy_arn = aws_iam_policy.cloudwatch_logs.arn
}

resource "aws_iam_role_policy_attachment" "cloudwatch_logs_alertmanager" {
  role       = aws_iam_role.alertmanager.name
  policy_arn = aws_iam_policy.cloudwatch_logs.arn
}
