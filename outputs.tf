// ============================================================================
// Output Values for Monitoring Stack
// ============================================================================

output "vpc_id" {
  description = "VPC ID for the monitoring infrastructure"
  value       = aws_vpc.monitoring.id
}

output "vpc_cidr" {
  description = "CIDR block of the monitoring VPC"
  value       = aws_vpc.monitoring.cidr_block
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = aws_subnet.public[*].id
}

output "monitoring_security_group_id" {
  description = "Security group ID for monitoring components"
  value       = aws_security_group.monitoring.id
}

output "prometheus_instance_id" {
  description = "Prometheus EC2 instance ID"
  value       = aws_instance.prometheus.id
}

output "prometheus_private_ip" {
  description = "Prometheus private IP address"
  value       = aws_instance.prometheus.private_ip
}

output "prometheus_public_ip" {
  description = "Prometheus public Elastic IP"
  value       = aws_eip.prometheus.public_ip
}

output "prometheus_url" {
  description = "Prometheus web UI URL"
  value       = "http://${aws_eip.prometheus.public_ip}:9090"
}

output "grafana_instance_id" {
  description = "Grafana EC2 instance ID"
  value       = aws_instance.grafana.id
}

output "grafana_private_ip" {
  description = "Grafana private IP address"
  value       = aws_instance.grafana.private_ip
}

output "grafana_public_ip" {
  description = "Grafana public Elastic IP"
  value       = aws_eip.grafana.public_ip
}

output "grafana_url" {
  description = "Grafana web UI URL"
  value       = "http://${aws_eip.grafana.public_ip}:3000"
}

output "grafana_credentials" {
  description = "Grafana admin credentials (username)"
  value       = "admin"
  sensitive   = false
}

output "grafana_password_note" {
  description = "Note about Grafana password"
  value       = "Change the default admin password immediately after first login"
}

output "alertmanager_instance_id" {
  description = "AlertManager EC2 instance ID"
  value       = aws_instance.alertmanager.id
}

output "alertmanager_private_ip" {
  description = "AlertManager private IP address"
  value       = aws_instance.alertmanager.private_ip
}

output "alertmanager_public_ip" {
  description = "AlertManager public Elastic IP"
  value       = aws_eip.alertmanager.public_ip
}

output "alertmanager_url" {
  description = "AlertManager web UI URL"
  value       = "http://${aws_eip.alertmanager.public_ip}:9093"
}

output "prometheus_role_arn" {
  description = "ARN of Prometheus IAM role"
  value       = aws_iam_role.prometheus.arn
}

output "grafana_role_arn" {
  description = "ARN of Grafana IAM role"
  value       = aws_iam_role.grafana.arn
}

output "alertmanager_role_arn" {
  description = "ARN of AlertManager IAM role"
  value       = aws_iam_role.alertmanager.arn
}

output "internet_gateway_id" {
  description = "Internet Gateway ID"
  value       = aws_internet_gateway.monitoring.id
}

output "route_table_id" {
  description = "Public route table ID"
  value       = aws_route_table.public.id
}

output "environment_name" {
  description = "Environment name"
  value       = var.environment
}

output "aws_region" {
  description = "AWS region"
  value       = var.region
}

output "quick_access_guide" {
  description = "Quick access guide for the monitoring stack"
  value = <<-EOT
    ==========================================
    Monitoring Stack - Quick Access Guide
    ==========================================
    
    Prometheus:
      URL: http://${aws_eip.prometheus.public_ip}:9090
      SSH: ssh -i key.pem ubuntu@${aws_eip.prometheus.public_ip}
    
    Grafana:
      URL: http://${aws_eip.grafana.public_ip}:3000
      Username: admin
      SSH: ssh -i key.pem ubuntu@${aws_eip.grafana.public_ip}
    
    AlertManager:
      URL: http://${aws_eip.alertmanager.public_ip}:9093
      SSH: ssh -i key.pem ubuntu@${aws_eip.alertmanager.public_ip}
    
    VPC Details:
      VPC ID: ${aws_vpc.monitoring.id}
      VPC CIDR: ${aws_vpc.monitoring.cidr_block}
      Region: ${var.region}
      Environment: ${var.environment}
    ==========================================
  EOT
}
