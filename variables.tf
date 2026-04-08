// ============================================================================
// Variables for IaC Monitoring Stack
// ============================================================================

variable "region" {
  description = "AWS region for resource deployment"
  type        = string
  default     = "us-east-1"

  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-[0-9]{1}$", var.region))
    error_message = "Region must be a valid AWS region format (e.g., us-east-1)."
  }
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "prod"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the monitoring VPC"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "Must be a valid CIDR block."
  }
}

variable "ami_id" {
  description = "AMI ID for EC2 instances (Ubuntu 22.04 LTS)"
  type        = string
  default     = "ami-0c55b159cbfafe1f0" # Ubuntu 22.04 LTS - us-east-1

  validation {
    condition     = startswith(var.ami_id, "ami-")
    error_message = "AMI ID must start with 'ami-'."
  }
}

variable "instance_types" {
  description = "Instance type configurations for monitoring components"
  type = object({
    prometheus   = string
    grafana      = string
    alertmanager = string
  })

  default = {
    prometheus   = "t3.medium"
    grafana      = "t3.micro"
    alertmanager = "t3.micro"
  }
}

variable "subnet_count" {
  description = "Number of public subnets to create"
  type        = number
  default     = 2

  validation {
    condition     = var.subnet_count > 0 && var.subnet_count <= 3
    error_message = "Subnet count must be between 1 and 3."
  }
}

variable "enable_monitoring_alerts" {
  description = "Enable CloudWatch alarms for monitoring stack"
  type        = bool
  default     = true
}

variable "alert_email" {
  description = "Email address for alert notifications"
  type        = string
  default     = "ops-team@example.com"

  validation {
    condition     = can(regex("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$", var.alert_email))
    error_message = "Must be a valid email address."
  }
}

variable "tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "enable_termination_protection" {
  description = "Enable termination protection for EC2 instances"
  type        = bool
  default     = true
}

variable "prometheus_retention_days" {
  description = "Data retention period for Prometheus in days"
  type        = number
  default     = 30

  validation {
    condition     = var.prometheus_retention_days > 0 && var.prometheus_retention_days <= 365
    error_message = "Retention days must be between 1 and 365."
  }
}

variable "grafana_admin_password" {
  description = "Grafana admin password"
  type        = string
  sensitive   = true
  default     = "ChangeMe@123" # Should be overridden in production

  validation {
    condition     = length(var.grafana_admin_password) >= 8
    error_message = "Password must be at least 8 characters long."
  }
}
