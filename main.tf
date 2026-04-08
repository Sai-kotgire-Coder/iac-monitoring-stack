terraform {
  required_version = ">= 1.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "terraform-state-monitoring"
    key            = "prod/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = "IaC-Monitoring-Stack"
      Environment = var.environment
      ManagedBy   = "Terraform"
      CreatedAt   = timestamp()
    }
  }
}

# VPC for monitoring infrastructure
resource "aws_vpc" "monitoring" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.environment}-monitoring-vpc"
  }
}

# Public subnets
resource "aws_subnet" "public" {
  count                   = 2
  vpc_id                  = aws_vpc.monitoring.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.environment}-public-subnet-${count.index + 1}"
  }
}

# Prometheus EC2 instance
resource "aws_instance" "prometheus" {
  ami                    = var.ami_id
  instance_type          = "t3.medium"
  subnet_id              = aws_subnet.public[0].id
  security_groups        = [aws_security_group.monitoring.id]
  iam_instance_profile   = aws_iam_instance_profile.prometheus.name
  
  user_data = base64encode(templatefile("${path.module}/scripts/init-prometheus.sh", {
    region = var.region
  }))

  tags = {
    Name = "${var.environment}-prometheus"
  }

  depends_on = [
    aws_internet_gateway.monitoring,
    aws_iam_instance_profile.prometheus
  ]
}

# Grafana EC2 instance
resource "aws_instance" "grafana" {
  ami                    = var.ami_id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public[1].id
  security_groups        = [aws_security_group.monitoring.id]
  iam_instance_profile   = aws_iam_instance_profile.grafana.name

  user_data = base64encode(templatefile("${path.module}/scripts/init-grafana.sh", {
    prometheus_url = "http://${aws_instance.prometheus.private_ip}:9090"
  }))

  tags = {
    Name = "${var.environment}-grafana"
  }

  depends_on = [aws_instance.prometheus]
}

# AlertManager EC2 instance
resource "aws_instance" "alertmanager" {
  ami                  = var.ami_id
  instance_type        = "t3.micro"
  subnet_id            = aws_subnet.public[0].id
  security_groups      = [aws_security_group.monitoring.id]
  iam_instance_profile = aws_iam_instance_profile.alertmanager.name

  user_data = base64encode(file("${path.module}/scripts/init-alertmanager.sh"))

  tags = {
    Name = "${var.environment}-alertmanager"
  }
}

# Security group for monitoring components
resource "aws_security_group" "monitoring" {
  name_prefix = "monitoring-"
  description = "Security group for monitoring stack"
  vpc_id      = aws_vpc.monitoring.id

  tags = {
    Name = "${var.environment}-monitoring-sg"
  }
}

# Prometheus port
resource "aws_vpc_security_group_ingress_rule" "prometheus" {
  security_group_id = aws_security_group.monitoring.id
  description       = "Prometheus metrics"
  from_port         = 9090
  to_port           = 9090
  ip_protocol       = "tcp"
  cidr_ipv4         = var.vpc_cidr
}

# Grafana port
resource "aws_vpc_security_group_ingress_rule" "grafana" {
  security_group_id = aws_security_group.monitoring.id
  description       = "Grafana web interface"
  from_port         = 3000
  to_port           = 3000
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

# Node Exporter port
resource "aws_vpc_security_group_ingress_rule" "node_exporter" {
  security_group_id = aws_security_group.monitoring.id
  description       = "Node Exporter metrics"
  from_port         = 9100
  to_port           = 9100
  ip_protocol       = "tcp"
  cidr_ipv4         = var.vpc_cidr
}

# AlertManager port
resource "aws_vpc_security_group_ingress_rule" "alertmanager" {
  security_group_id = aws_security_group.monitoring.id
  description       = "AlertManager"
  from_port         = 9093
  to_port           = 9093
  ip_protocol       = "tcp"
  cidr_ipv4         = var.vpc_cidr
}

# Egress rule - Allow outbound traffic
resource "aws_vpc_security_group_egress_rule" "allow_all" {
  security_group_id = aws_security_group.monitoring.id
  description       = "Allow all outbound traffic"
  from_port         = -1
  to_port           = -1
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# Internet Gateway
resource "aws_internet_gateway" "monitoring" {
  vpc_id = aws_vpc.monitoring.id

  tags = {
    Name = "${var.environment}-monitoring-igw"
  }
}

# Route table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.monitoring.id

  route {
    cidr_block      = "0.0.0.0/0"
    gateway_id      = aws_internet_gateway.monitoring.id
  }

  tags = {
    Name = "${var.environment}-public-rt"
  }
}

# Route table association
resource "aws_route_table_association" "public" {
  count          = 2
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# IAM role for Prometheus
resource "aws_iam_role" "prometheus" {
  name_prefix = "prometheus-"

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
}

# IAM policy for Prometheus - CloudWatch and EC2
resource "aws_iam_policy" "prometheus" {
  name_prefix = "prometheus-"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:GetMetricData",
          "cloudwatch:ListMetrics",
          "ec2:DescribeInstances",
          "rds:DescribeDBInstances",
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "prometheus" {
  role       = aws_iam_role.prometheus.name
  policy_arn = aws_iam_policy.prometheus.arn
}

resource "aws_iam_instance_profile" "prometheus" {
  name_prefix = "prometheus-"
  role        = aws_iam_role.prometheus.name
}

# IAM role for Grafana
resource "aws_iam_role" "grafana" {
  name_prefix = "grafana-"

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
}

resource "aws_iam_instance_profile" "grafana" {
  name_prefix = "grafana-"
  role        = aws_iam_role.grafana.name
}

# IAM role for AlertManager
resource "aws_iam_role" "alertmanager" {
  name_prefix = "alertmanager-"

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
}

resource "aws_iam_instance_profile" "alertmanager" {
  name_prefix = "alertmanager-"
  role        = aws_iam_role.alertmanager.name
}

# Data source for availability zones
data "aws_availability_zones" "available" {
  state = "available"
}
