// ============================================================================
// EC2 Instances for Monitoring Components
// ============================================================================

# ====== Prometheus Instance ======

resource "aws_instance" "prometheus" {
  ami                    = var.ami_id
  instance_type          = var.instance_types.prometheus
  subnet_id              = aws_subnet.public[0].id
  security_groups        = [aws_security_group.monitoring.id]
  iam_instance_profile   = aws_iam_instance_profile.prometheus.name
  disable_api_termination = var.enable_termination_protection
  
  user_data = base64encode(templatefile("${path.module}/scripts/init-prometheus.sh", {
    region                  = var.region
    prometheus_retention    = var.prometheus_retention_days
  }))

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  monitoring = true

  tags = {
    Name = "${var.environment}-prometheus"
  }

  depends_on = [
    aws_internet_gateway.monitoring,
    aws_iam_instance_profile.prometheus
  ]
}

# ====== Grafana Instance ======

resource "aws_instance" "grafana" {
  ami                    = var.ami_id
  instance_type          = var.instance_types.grafana
  subnet_id              = aws_subnet.public[1].id
  security_groups        = [aws_security_group.monitoring.id]
  iam_instance_profile   = aws_iam_instance_profile.grafana.name
  disable_api_termination = var.enable_termination_protection

  user_data = base64encode(templatefile("${path.module}/scripts/init-grafana.sh", {
    prometheus_url          = "http://${aws_instance.prometheus.private_ip}:9090"
    grafana_admin_password  = var.grafana_admin_password
  }))

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  monitoring = true

  tags = {
    Name = "${var.environment}-grafana"
  }

  depends_on = [aws_instance.prometheus]
}

# ====== AlertManager Instance ======

resource "aws_instance" "alertmanager" {
  ami                    = var.ami_id
  instance_type          = var.instance_types.alertmanager
  subnet_id              = aws_subnet.public[0].id
  security_groups        = [aws_security_group.monitoring.id]
  iam_instance_profile   = aws_iam_instance_profile.alertmanager.name
  disable_api_termination = var.enable_termination_protection

  user_data = base64encode(templatefile("${path.module}/scripts/init-alertmanager.sh", {
    alert_email = var.alert_email
  }))

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  monitoring = true

  tags = {
    Name = "${var.environment}-alertmanager"
  }

  depends_on = [aws_instance.prometheus]
}

# ====== Elastic IPs for Static Access ======

resource "aws_eip" "prometheus" {
  instance = aws_instance.prometheus.id
  domain   = "vpc"

  tags = {
    Name = "${var.environment}-prometheus-eip"
  }

  depends_on = [aws_internet_gateway.monitoring]
}

resource "aws_eip" "grafana" {
  instance = aws_instance.grafana.id
  domain   = "vpc"

  tags = {
    Name = "${var.environment}-grafana-eip"
  }

  depends_on = [aws_internet_gateway.monitoring]
}

resource "aws_eip" "alertmanager" {
  instance = aws_instance.alertmanager.id
  domain   = "vpc"

  tags = {
    Name = "${var.environment}-alertmanager-eip"
  }

  depends_on = [aws_internet_gateway.monitoring]
}
