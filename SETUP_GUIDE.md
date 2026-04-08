# IaC Monitoring Stack - Setup Guide

> Complete step-by-step guide to deploy and configure the Terraform-based monitoring infrastructure.

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Architecture Overview](#architecture-overview)
3. [Phase 1: Environment Preparation](#phase-1-environment-preparation)
4. [Phase 2: Infrastructure Deployment](#phase-2-infrastructure-deployment)
5. [Phase 3: Monitoring Configuration](#phase-3-monitoring-configuration)
6. [Phase 4: Validation & Testing](#phase-4-validation-testing)
7. [Post-Deployment Tasks](#post-deployment-tasks)

---

## Prerequisites

### Required Tools
```bash
# Check versions
terraform --version          # >= 1.0
aws --version               # >= 2.0
ssh -V                      # Any version
curl --version              # Any version

# Install tools (macOS)
brew install terraform aws-cli
```

### AWS Requirements
- AWS Account with appropriate permissions
- EC2, VPC, IAM, S3, DynamoDB access
- AWS credentials configured locally

### Verify AWS Access
```bash
# Test AWS credentials
aws sts get-caller-identity
# Output should show your account info

# Check IAM permissions
aws ec2 describe-instances --max-results 1
```

### SSH Key Pair
```bash
# Create SSH key if not exists
aws ec2 create-key-pair --key-name monitoring-key \
  --query 'KeyMaterial' > monitoring-key.pem
chmod 600 monitoring-key.pem

# Add to SSH agent
ssh-add monitoring-key.pem
```

### Terraform Variables
Create `terraform.tfvars` in the project directory:
```hcl
# terraform.tfvars
region     = "us-east-1"
environment = "prod"
vpc_cidr   = "10.0.0.0/16"
alert_email = "ops-team@example.com"

# Optional overrides
instance_types = {
  prometheus   = "t3.medium"
  grafana      = "t3.micro"
  alertmanager = "t3.micro"
}
```

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────┐
│  AWS VPC (10.0.0.0/16)                              │
│  ┌────────────────────────────────────────────────┐ │
│  │  Internet Gateway                              │ │
│  └────────────────┬─────────────────────────────┘ │
│                   │                                │
│  ┌────────────────┴─────────────────────────────┐ │
│  │  Public Route Table                          │ │
│  └──┬──────────────────────────┬────────────┬───┘ │
│     │                          │            │      │
│  ┌──▼───────────┐  ┌──────────▼──┐  ┌──────▼───┐  │
│  │ Public SN-1  │  │ Public SN-2  │  │ Private  │  │
│  │ (10.0.0.0/24)│  │(10.0.1.0/24) │  │   (opt)  │  │
│  │              │  │              │  │          │  │
│  │ Prometheus   │  │ Grafana      │  │ Future   │  │
│  │ AlertManager │  │              │  │          │  │
│  └──────────────┘  └──────────────┘  └──────────┘  │
│                                                     │
│  Security Group: monitoring-sg                    │
│  ├─ Ingress: 9090 (Prometheus) - VPC CIDR only   │
│  ├─ Ingress: 3000 (Grafana) - 0.0.0.0/0         │
│  ├─ Ingress: 9100 (Node Exporter) - VPC CIDR    │
│  ├─ Ingress: 9093 (AlertManager) - VPC CIDR     │
│  ├─ Ingress: 22 (SSH) - 0.0.0.0/0              │
│  └─ Egress: All traffic allowed                 │
└─────────────────────────────────────────────────────┘
```

---

## Phase 1: Environment Preparation

### Step 1.1: Clone Repository
```bash
cd ~/Documents/sai/portfolio
ls -la "IaC Monitoring Stack/"
```

### Step 1.2: Create Backend Resources (One-Time Setup)

**Create S3 bucket for state:**
```bash
# Create bucket
aws s3 mb s3://terraform-state-monitoring --region us-east-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket terraform-state-monitoring \
  --versioning-configuration Status=Enabled

# Enable encryption
aws s3api put-bucket-encryption \
  --bucket terraform-state-monitoring \
  --server-side-encryption-configuration '{
    "Rules": [{
      "ApplyServerSideEncryptionByDefault": {
        "SSEAlgorithm": "AES256"
      }
    }]
  }'

# Block public access
aws s3api put-public-access-block \
  --bucket terraform-state-monitoring \
  --public-access-block-configuration \
  "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"

# Verify
aws s3 ls | grep terraform-state-monitoring
```

**Create DynamoDB table for state locking:**
```bash
aws dynamodb create-table \
  --table-name terraform-locks \
  --attribute-definitions \
    AttributeName=LockID,AttributeType=S \
  --key-schema \
    AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1

# Verify
aws dynamodb list-tables | grep terraform-locks
```

### Step 1.3: Initialize Terraform
```bash
cd "IaC Monitoring Stack"

# Initialize Terraform
terraform init

# Verify initialization
ls -la .terraform
terraform providers

# Validate configuration
terraform validate
```

### Step 1.4: Create terraform.tfvars
```bash
cat > terraform.tfvars << 'EOF'
# AWS Configuration
region      = "us-east-1"
environment = "prod"
vpc_cidr    = "10.0.0.0/16"

# Monitoring Configuration
alert_email                = "ops-team@example.com"
prometheus_retention_days  = 30
grafana_admin_password     = "ChangeMe@12345"  # Change immediately!

# Instance Configuration
instance_types = {
  prometheus   = "t3.medium"
  grafana      = "t3.micro"
  alertmanager = "t3.micro"
}

# Optional
enable_monitoring_alerts       = true
enable_termination_protection = true
subnet_count                  = 2

# Tags
tags = {
  Owner       = "DevOps Team"
  CostCenter  = "Infrastructure"
  Project     = "IaC-Monitoring"
}
EOF

# Verify
cat terraform.tfvars
```

---

## Phase 2: Infrastructure Deployment

### Step 2.1: Plan Deployment
```bash
# Generate plan
terraform plan -out=tfplan

# Review plan output
# Key items to verify:
# - 1 VPC will be created
# - 2 Subnets will be created
# - 3 EC2 instances will be launched
# - 3 Elastic IPs will be allocated
# - IAM roles will be created
```

### Step 2.2: Apply Infrastructure
```bash
# Apply the plan
terraform apply tfplan

# Output will show:
# - VPC ID
# - Subnet IDs
# - EC2 Instance IDs
# - Elastic IP addresses
# - Access URLs
```

### Step 2.3: Verify Infrastructure
```bash
# Get outputs
terraform output

# Get specific outputs
terraform output prometheus_url
terraform output grafana_url
terraform output alertmanager_url

# Save outputs for later
terraform output -json > outputs.json
```

### Step 2.4: Monitor Instance Startup
```bash
# Get instance IDs
PROMETHEUS_ID=$(terraform output -raw prometheus_instance_id)
GRAFANA_ID=$(terraform output -raw grafana_instance_id)
ALERTMANAGER_ID=$(terraform output -raw alertmanager_instance_id)

# Check instance status (should transition to running)
aws ec2 describe-instances --instance-ids $PROMETHEUS_ID \
  --query 'Reservations[0].Instances[0].[State.Name, PublicIpAddress]'

# Wait for status checks to pass (2-3 minutes)
aws ec2 describe-instance-status --instance-ids $PROMETHEUS_ID \
  --query 'InstanceStatuses[0].[InstanceStatus.Status, SystemStatus.Status]'

# Watch logs in real-time
PROMETHEUS_IP=$(terraform output -raw prometheus_public_ip)
ssh -i monitoring-key.pem ubuntu@$PROMETHEUS_IP "tail -f /var/log/cloud-init-output.log"
```

---

## Phase 3: Monitoring Configuration

### Step 3.1: Access Prometheus
```bash
# Get Prometheus URL
PROM_URL=$(terraform output -raw prometheus_url)
echo $PROM_URL

# SSH into Prometheus instance
PROM_IP=$(terraform output -raw prometheus_public_ip)
ssh -i monitoring-key.pem ubuntu@$PROM_IP

# Inside Prometheus instance
# Check if Prometheus is running
sudo systemctl status prometheus

# Check configuration
sudo cat /etc/prometheus/prometheus.yml | head -30

# Verify Prometheus is serving requests
curl -s http://localhost:9090/-/healthy
```

### Step 3.2: Configure Prometheus Scrape Targets
```bash
# Login to Prometheus instance
PROM_IP=$(terraform output -raw prometheus_public_ip)
ssh -i monitoring-key.pem ubuntu@$PROM_IP

# Edit prometheus configuration
sudo nano /etc/prometheus/prometheus.yml

# Add scrape configs for monitoring components
# Then reload:
sudo systemctl reload prometheus

# Verify targets loaded
curl -s http://localhost:9090/api/v1/targets | jq '.data.activeTargets'
```

### Step 3.3: Access Grafana
```bash
# Get Grafana URL
GRAFANA_URL=$(terraform output -raw grafana_url)
echo "Access Grafana at: $GRAFANA_URL"

# Default credentials
# Username: admin
# Password: (from terraform.tfvars - grafana_admin_password)

# SSH into Grafana instance
GRAFANA_IP=$(terraform output -raw grafana_public_ip)
ssh -i monitoring-key.pem ubuntu@$GRAFANA_IP

# Check Grafana status
sudo systemctl status grafana-server

# View Grafana logs
sudo tail -f /var/log/grafana/grafana.log
```

### Step 3.4: Configure Grafana Data Sources
```bash
# Access Grafana web UI at http://<grafana-ip>:3000

# Steps in Grafana UI:
# 1. Login with admin credentials
# 2. Go to Configuration → Data Sources
# 3. Click "Add data source"
# 4. Select "Prometheus"
# 5. URL: http://<prometheus-private-ip>:9090
# 6. Click "Save & Test"
# 7. Import dashboards from Grafana Hub
```

### Step 3.5: Configure AlertManager
```bash
# SSH into AlertManager instance
ALERTMANAGER_IP=$(terraform output -raw alertmanager_public_ip)
ssh -i monitoring-key.pem ubuntu@$ALERTMANAGER_IP

# Check AlertManager status
sudo systemctl status alertmanager

# View configuration
sudo cat /etc/alertmanager/alertmanager.yml

# Configure email alerts
sudo nano /etc/alertmanager/alertmanager.yml

# Update SMTP configuration:
# global:
#   resolve_timeout: 5m
#   smtp_smarthost: 'smtp.gmail.com:587'
#   smtp_auth_username: 'your-email@gmail.com'
#   smtp_auth_password: 'app-specific-password'

# Reload configuration
sudo systemctl reload alertmanager
```

---

## Phase 4: Validation & Testing

### Step 4.1: Verify Service Health
```bash
# Check all services responding
PROM_URL=$(terraform output -raw prometheus_url)
GRAFANA_URL=$(terraform output -raw grafana_url)
ALERT_URL=$(terraform output -raw alertmanager_url)

# Prometheus
curl -s $PROM_URL/-/healthy
# Expected: "Prometheus Server is Healthy."

# Grafana
curl -s $GRAFANA_URL/api/health
# Expected: {"status":"ok",...}

# AlertManager
curl -s $ALERT_URL/-/healthy
# Expected: "Alertmanager is Healthy."
```

### Step 4.2: Query Prometheus Metrics
```bash
# Via curl
PROM_URL=$(terraform output -raw prometheus_url)

# Get all metrics
curl -s "$PROM_URL/api/v1/query?query=up" | jq

# Get node exporter metrics
curl -s "$PROM_URL/api/v1/query?query=node_memory_MemAvailable_bytes" | jq

# Get active alerts
curl -s "$PROM_URL/api/v1/alerts" | jq '.data.alerts'
```

### Step 4.3: Test Alert Firing
```bash
# Create a test alert (Prometheus instance)
PROM_IP=$(terraform output -raw prometheus_public_ip)
ssh -i monitoring-key.pem ubuntu@$PROM_IP

# Create test alert rule
sudo tee /etc/prometheus/test-alert.yml << 'EOF'
groups:
  - name: TestAlerts
    interval: 30s
    rules:
      - alert: TestAlert
        expr: up == 0
        for: 1m
        annotations:
          summary: "Test Alert"
          description: "This is a test alert"
EOF

# Add to Prometheus configuration
sudo nano /etc/prometheus/prometheus.yml
# Add: - /etc/prometheus/test-alert.yml

sudo systemctl reload prometheus

# Check AlertManager received the alert
curl -s http://<alertmanager-ip>:9093/api/v1/alerts
```

### Step 4.4: Verify Data Persistence
```bash
# Check Prometheus data storage
PROM_IP=$(terraform output -raw prometheus_public_ip)
ssh -i monitoring-key.pem ubuntu@$PROM_IP

# Check storage usage
du -sh /var/lib/prometheus/

# Verify data retention configuration
sudo grep retention /etc/prometheus/prometheus.yml

# Expected: retention: 30d (or configured value)
```

---

## Post-Deployment Tasks

### Security Hardening
```bash
# 1. Update Grafana admin password
# Via UI: Admin → Admin Profile → Change Password

# 2. Restrict SSH access
# Update security group in AWS console or:
SECURITY_GROUP_ID=$(terraform output -raw monitoring_security_group_id)
aws ec2 authorize-security-group-ingress \
  --group-id $SECURITY_GROUP_ID \
  --protocol tcp \
  --port 22 \
  --cidr YOUR_IP/32

# 3. Enable HTTPS (future - requires certificate)
```

### Backup Configuration
```bash
# Backup Prometheus config
PROM_IP=$(terraform output -raw prometheus_public_ip)
scp -i monitoring-key.pem ubuntu@$PROM_IP:/etc/prometheus/* ./backups/prometheus/

# Backup Grafana dashboards (via API)
GRAFANA_URL=$(terraform output -raw grafana_url)
curl -s $GRAFANA_URL/api/dashboards/db \
  -H "Authorization: Bearer $GRAFANA_API_KEY" > dashboards.json
```

### Monitoring Stack Itself
```bash
# Monitor the monitoring infrastructure
# Set up CloudWatch alarms for EC2 instances:
aws ec2 describe-instances \
  --instance-ids $(terraform output -raw prometheus_instance_id) \
  --query 'Reservations[0].Instances[0].[InstanceId, State.Name]'
```

### Documentation
```bash
# Save important information
terraform output -json > infrastructure.json
echo "Infrastructure deployed: $(date)" >> deployment.log
```

---

## Troubleshooting Common Issues

### Instances Not Starting
```bash
# Check instance logs
aws ec2 get-console-output --instance-id <instance-id>

# SSH and check cloud-init logs
ssh ubuntu@<instance-ip> "tail -100 /var/log/cloud-init-output.log"

# Check service status
ssh ubuntu@<instance-ip> "sudo systemctl status prometheus"
```

### Prometheus Not Scraping Targets
```bash
# Check Prometheus config
curl -s http://<prometheus-ip>:9090/api/v1/targets

# Verify targets health
curl -s http://<prometheus-ip>:9090/api/v1/targets | jq '.data'

# Check logs
ssh ubuntu@<prometheus-ip> "sudo journalctl -u prometheus -n 50"
```

### Network Connectivity Issues
```bash
# Verify security group rules
aws ec2 describe-security-groups --group-ids <sg-id>

# Test port connectivity
nc -zv <instance-ip> 9090  # Prometheus
nc -zv <instance-ip> 3000  # Grafana
nc -zv <instance-ip> 9093  # AlertManager
```

## Cleanup & Teardown

To remove all resources:
```bash
# Review what will be destroyed
terraform plan -destroy

# Destroy infrastructure
terraform destroy

# Verify deletion
aws ec2 describe-instances --filters "Name=tag:Project,Values=IaC-Monitoring-Stack"

# Remove state files (optional)
rm -rf .terraform tfplan terraform.tfstate*
```

---

**Last Updated**: April 2026  
**Version**: 1.0  
**Estimated Setup Time**: 15-20 minutes  

For additional help, see [TROUBLESHOOTING.md](TROUBLESHOOTING.md) and [RESOURCES.md](RESOURCES.md).
