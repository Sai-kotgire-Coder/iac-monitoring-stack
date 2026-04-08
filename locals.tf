// ============================================================================
// Local Values & Computed Variables
// ============================================================================

locals {
  # Environment-based naming
  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      Project     = "IaC-Monitoring-Stack"
      ManagedBy   = "Terraform"
      CreatedAt   = timestamp()
    }
  )

  # Instance naming
  prometheus_name   = "${var.environment}-prometheus"
  grafana_name      = "${var.environment}-grafana"
  alertmanager_name = "${var.environment}-alertmanager"

  # Monitoring configuration
  metrics_retention_days = var.prometheus_retention_days
  alert_email           = var.alert_email

  # Account and region information
  account_id = data.aws_caller_identity.current.account_id
  region     = data.aws_region.current.name

  # ARNs for resources
  monitoring_stack_arn = "arn:aws:ec2:${local.region}:${local.account_id}:instance/*"
}
