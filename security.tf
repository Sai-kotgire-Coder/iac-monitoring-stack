// ============================================================================
// Security Groups & Network Access Control
// ============================================================================

# Security group for monitoring components
resource "aws_security_group" "monitoring" {
  name_prefix = "monitoring-"
  description = "Security group for monitoring stack (Prometheus, Grafana, AlertManager)"
  vpc_id      = aws_vpc.monitoring.id

  tags = {
    Name = "${var.environment}-monitoring-sg"
  }

  depends_on = [aws_vpc.monitoring]
}

# Ingress: Prometheus metrics scraping (internal only)
resource "aws_vpc_security_group_ingress_rule" "prometheus" {
  security_group_id = aws_security_group.monitoring.id
  description       = "Prometheus metrics endpoint (internal)"
  from_port         = 9090
  to_port           = 9090
  ip_protocol       = "tcp"
  cidr_ipv4         = var.vpc_cidr
  tags = {
    Name = "prometheus-metrics"
  }
}

# Ingress: Grafana web interface (public access)
resource "aws_vpc_security_group_ingress_rule" "grafana" {
  security_group_id = aws_security_group.monitoring.id
  description       = "Grafana web interface (public)"
  from_port         = 3000
  to_port           = 3000
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
  tags = {
    Name = "grafana-web"
  }
}

# Ingress: Node Exporter metrics (internal only)
resource "aws_vpc_security_group_ingress_rule" "node_exporter" {
  security_group_id = aws_security_group.monitoring.id
  description       = "Node Exporter metrics (internal)"
  from_port         = 9100
  to_port           = 9100
  ip_protocol       = "tcp"
  cidr_ipv4         = var.vpc_cidr
  tags = {
    Name = "node-exporter"
  }
}

# Ingress: AlertManager (internal only)
resource "aws_vpc_security_group_ingress_rule" "alertmanager" {
  security_group_id = aws_security_group.monitoring.id
  description       = "AlertManager API and clustering"
  from_port         = 9093
  to_port           = 9093
  ip_protocol       = "tcp"
  cidr_ipv4         = var.vpc_cidr
  tags = {
    Name = "alertmanager"
  }
}

# Ingress: SSH access (restricted - change in production)
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.monitoring.id
  description       = "SSH access (restrict this in production)"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"  # Should be restricted to your IP
  tags = {
    Name = "ssh-access"
  }
}

# Ingress: HTTP (for Let's Encrypt if HTTPS is added)
resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.monitoring.id
  description       = "HTTP traffic (for redirect to HTTPS)"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
  tags = {
    Name = "http"
  }
}

# Ingress: HTTPS (for future SSL/TLS)
resource "aws_vpc_security_group_ingress_rule" "https" {
  security_group_id = aws_security_group.monitoring.id
  description       = "HTTPS traffic (for SSL/TLS)"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
  tags = {
    Name = "https"
  }
}

# Egress rule - Allow all outbound traffic
resource "aws_vpc_security_group_egress_rule" "allow_all" {
  security_group_id = aws_security_group.monitoring.id
  description       = "Allow all outbound traffic"
  from_port         = -1
  to_port           = -1
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
  tags = {
    Name = "allow-all-egress"
  }
}

# Egress rule - Allow DNS queries
resource "aws_vpc_security_group_egress_rule" "dns" {
  security_group_id = aws_security_group.monitoring.id
  description       = "Allow DNS queries"
  from_port         = 53
  to_port           = 53
  ip_protocol       = "udp"
  cidr_ipv4         = "0.0.0.0/0"
  tags = {
    Name = "dns"
  }
}
