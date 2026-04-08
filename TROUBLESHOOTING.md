# IaC Monitoring Stack - Troubleshooting Guide

> Solutions for common issues encountered during deployment and operation of the monitoring infrastructure.

## Table of Contents
1. [Terraform Issues](#terraform-issues)
2. [Infrastructure Deployment Issues](#infrastructure-deployment-issues)
3. [Service Startup Issues](#service-startup-issues)
4. [Monitoring & Alerting Issues](#monitoring--alerting-issues)
5. [Network & Connectivity Issues](#network--connectivity-issues)
6. [Performance Issues](#performance-issues)
7. [Data & State Issues](#data--state-issues)
8. [Security Issues](#security-issues)

---

## Terraform Issues

### Issue: "Backend initialization failed"
**Symptoms:**
```
Error: Error building S3 backend: S3 bucket does not exist
```

**Diagnosis:**
```bash
# Check if S3 bucket exists
aws s3 ls | grep terraform-state-monitoring

# Check if DynamoDB table exists
aws dynamodb list-tables | grep terraform-locks
```

**Solution:**
```bash
# Create S3 bucket
aws s3 mb s3://terraform-state-monitoring --region us-east-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket terraform-state-monitoring \
  --versioning-configuration Status=Enabled

# Create DynamoDB table
aws dynamodb create-table \
  --table-name terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST

# Reinitialize
terraform init
```

---

### Issue: "Resource already exists" / "Name is already taken"
**Symptoms:**
```
Error: Error creating resource: InvalidGroup.Duplicate: The security group 'monitoring-sg' already exists
```

**Diagnosis:**
```bash
# Check existing resources
aws ec2 describe-security-groups | grep monitoring
aws ec2 describe-instances | grep -i monitoring

# Check Terraform state
terraform state list
```

**Solution:**
```bash
# Option 1: Change resource names in variables.tf
# Option 2: Import existing resources
terraform import aws_security_group.monitoring sg-12345678

# Option 3: Use different prefix with locals
# Edit locals.tf and change naming prefix
```

---

### Issue: "Invalid provider configuration"
**Symptoms:**
```
Error: AWS account number validation failed
Error: Unable to assume role
```

**Diagnosis:**
```bash
# Check AWS credentials
aws sts get-caller-identity
echo $AWS_ACCESS_KEY_ID
echo $AWS_SECRET_ACCESS_KEY

# Check region
aws ec2 describe-regions --region $AWS_REGION
```

**Solution:**
```bash
# Reconfigure AWS credentials
aws configure

# Verify credentials work
aws sts get-caller-identity

# Reinitialize Terraform
terraform init -reconfigure

# Export credentials explicitly
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_REGION="us-east-1"
```

---

### Issue: "Variable validation failed"
**Symptoms:**
```
Error: Invalid value for variable "environment"
Error: "environment" must be one of: dev, staging, prod
```

**Solution:**
```bash
# Fix terraform.tfvars
cat >> terraform.tfvars << 'EOF'
environment = "prod"  # Change to: dev, staging, or prod
region = "us-east-1"
EOF

# Validate again
terraform validate
```

---

## Infrastructure Deployment Issues

### Issue: "EC2 instance launch fails"
**Symptoms:**
```
Error: Error creating instance: UnauthorizedOperation
Error: InsufficientInstanceCapacity
```

**Diagnosis:**
```bash
# Check instance type availability
aws ec2 describe-instance-types \
  --instance-types t3.medium t3.micro \
  --region us-east-1

# Check AMI availability
aws ec2 describe-images --image-ids ami-0c55b159cbfafe1f0 \
  --region us-east-1

# Check account limits
aws service-quotas list-service-quotas --service-code ec2 \
  --query 'ServiceQuotas[?QuotaName==`Running On-Demand Standard instances`]'
```

**Solution:**
```bash
# Option 1: Change instance type
terraform apply -var="instance_types={prometheus=\"t3.small\",grafana=\"t2.micro\",alertmanager=\"t2.micro\"}"

# Option 2: Use different AMI
terraform apply -var='ami_id=ami-0c55b159cbfafe1f0'  # Different region AMI

# Option 3: Request quota increase
aws service-quotas request-service-quota-increase \
  --service-code ec2 \
  --quota-code L-1216C47A \
  --desired-value 20 \
  --region us-east-1

# Option 4: Change region
terraform apply -var='region=us-west-2'
```

---

### Issue: "VPC quota exceeded"
**Symptoms:**
```
Error: Error creating VPC: VpcLimitExceeded
```

**Solution:**
```bash
# List existing VPCs
aws ec2 describe-vpcs --query 'Vpcs[*].[VpcId,CidrBlock,Tags]'

# Delete unused VPCs
aws ec2 delete-vpc --vpc-id vpc-12345678

# Or request quota increase
aws service-quotas request-service-quota-increase \
  --service-code vpc \
  --quota-code L-F678F1CE \
  --desired-value 10
```

---

### Issue: "Subnet CIDR conflicts"
**Symptoms:**
```
Error: Error creating subnet: InvalidParameterValue - CIDR block overlaps
```

**Solution:**
```bash
# Check existing subnets
aws ec2 describe-subnets \
  --filters "Name=vpc-id,Values=vpc-xxxxx" \
  --query 'Subnets[*].[SubnetId,CidrBlock]'

# Use different CIDR block
terraform apply -var='vpc_cidr=10.1.0.0/16'
```

---

## Service Startup Issues

### Issue: "Prometheus service not starting"
**Symptoms:**
```bash
# SSH into Prometheus instance
ssh ubuntu@<prometheus-ip>
sudo systemctl status prometheus
# Output: failed (code=exited, status=2)
```

**Diagnosis:**
```bash
# Check logs
sudo journalctl -u prometheus -n 50 -e

# Check configuration syntax
sudo prometheus --config.file=/etc/prometheus/prometheus.yml --check-config

# Check permissions
ls -la /etc/prometheus/ /var/lib/prometheus/
```

**Solution:**
```bash
# Fix configuration syntax errors
sudo nano /etc/prometheus/prometheus.yml
# Check for:
# - Missing colons
# - Incorrect indentation
# - Invalid YAML syntax

# Fix permissions
sudo chown -R prometheus:prometheus /var/lib/prometheus
sudo chown -R prometheus:prometheus /etc/prometheus

# Restart service
sudo systemctl restart prometheus
sudo journalctl -u prometheus -f  # Watch logs
```

---

### Issue: "Grafana service not starting"
**Symptoms:**
```bash
sudo systemctl status grafana-server
# Output: activating (auto-restart) (Result: exit-code)
```

**Diagnosis:**
```bash
# Check logs
sudo tail -100 /var/log/grafana/grafana.log

# Check config
sudo cat /etc/grafana/grafana.ini | grep -A5 "server"

# Check port binding
sudo ss -tulpn | grep 3000
```

**Solution:**
```bash
# Fix permissions
sudo chown -R grafana:grafana /etc/grafana
sudo chown -R grafana:grafana /var/lib/grafana

# Fix database issues
sudo rm -f /var/lib/grafana/grafana.db
sudo systemctl restart grafana-server

# Check if port is already in use
sudo lsof -i :3000
# Kill conflicting process if needed
sudo kill -9 <pid>

# Restart
sudo systemctl restart grafana-server
```

---

### Issue: "AlertManager not starting"
**Symptoms:**
```bash
sudo systemctl status alertmanager
# Output: inactive (dead)
```

**Diagnosis:**
```bash
# Check logs
sudo journalctl -u alertmanager -n 50

# Check configuration syntax
sudo alertmanager --config.file=/etc/alertmanager/alertmanager.yml --check-config

# Check port
sudo ss -tulpn | grep 9093
```

**Solution:**
```bash
# Fix configuration
sudo nano /etc/alertmanager/alertmanager.yml
# Verify valid YAML syntax

# Check configuration
sudo alertmanager --config.file=/etc/alertmanager/alertmanager.yml --check-config

# Restart
sudo systemctl restart alertmanager
sudo journalctl -u alertmanager -f
```

---

## Monitoring & Alerting Issues

### Issue: "Prometheus targets showing as DOWN"
**Symptoms:**
```
Targets page shows: "UP" as down, value is 0
```

**Diagnosis:**
```bash
# SSH to Prometheus instance
ssh ubuntu@<prometheus-ip>

# Check targets endpoint
curl -s http://localhost:9090/api/v1/targets | jq '.data.activeTargets[]'

# Check Prometheus configuration
sudo cat /etc/prometheus/prometheus.yml | grep -A10 "scrape_configs"

# Check network connectivity from Prometheus to targets
curl -v <target-ip>:<target-port>/metrics
```

**Solution:**
```bash
# Fix scrape configs
sudo nano /etc/prometheus/prometheus.yml

# Ensure correct target addresses and ports
# Example:
# global:
#   scrape_interval: 15s
# scrape_configs:
#   - job_name: 'prometheus'
#     static_configs:
#       - targets: ['localhost:9090']
#   - job_name: 'node'
#     static_configs:
#       - targets: ['<alertmanager-ip>:9100']

# Reload Prometheus
sudo systemctl reload prometheus

# Verify targets are up
curl -s http://localhost:9090/api/v1/targets | jq '.data.activeTargets[] | .health'
```

---

### Issue: "Grafana can't connect to Prometheus"
**Symptoms:**
```
Data source test failed: Get "http://10.0.0.10:9090/graph": connection refused
```

**Diagnosis:**
```bash
# Check Prometheus is running
ps aux | grep prometheus

# Check port listening
sudo ss -tulpn | grep 9090

# Test network connectivity from Grafana instance
curl -v http://<prometheus-private-ip>:9090/metrics
```

**Solution:**
```bash
# SSH to Grafana instance and test
ssh ubuntu@<grafana-ip>

# Test Prometheus connectivity
curl -v http://<prometheus-private-ip>:9090/-/healthy

# Get correct Prometheus private IP
aws ec2 describe-instances \
  --instance-ids <prometheus-instance-id> \
  --query 'Reservations[0].Instances[0].PrivateIpAddress'

# Update Grafana data source
# Via UI: Configuration → Data Sources → Prometheus
# Change URL to: http://<correct-private-ip>:9090
# Click "Save & Test"

# Or via API
curl -X PUT http://localhost:3000/api/datasources/1 \
  -H "Content-Type: application/json" \
  -d '{
    "url": "http://<prometheus-private-ip>:9090",
    "access": "proxy"
  }' \
  -u admin:admin
```

---

### Issue: "Alerts not firing"
**Symptoms:**
```
Prometheus Alerts tab shows no alerts firing
AlertManager shows no alerts
```

**Diagnosis:**
```bash
# SSH to Prometheus
ssh ubuntu@<prometheus-ip>

# Check alert rules loaded
curl -s http://localhost:9090/api/v1/rules | jq '.data.groups[].rules[].name'

# Check alert evaluation
curl -s http://localhost:9090/api/v1/alerts | jq '.data.alerts'

# Check AlertManager connectivity
curl -v http://<alertmanager-ip>:9093

# Check Prometheus logs
sudo journalctl -u prometheus | grep -i alert
```

**Solution:**
```bash
# Add test alert rule
sudo tee /etc/prometheus/test-alert.yml << 'EOF'
groups:
  - name: TestGroup
    interval: 30s
    rules:
      - alert: TestAlert
        expr: up{job="prometheus"} == 0
        for: 1m
        annotations:
          summary: "Test Alert Fired"
EOF

# Add to prometheus.yml
sudo nano /etc/prometheus/prometheus.yml
# Add under rule_files:
#   - "/etc/prometheus/test-alert.yml"

# Reload
sudo systemctl reload prometheus

# Verify alerts loaded
curl -s http://localhost:9090/api/v1/rules | jq '.data.groups'

# Check AlertManager received alerts
curl -s http://<alertmanager-ip>:9093/api/v1/alerts | jq
```

---

## Network & Connectivity Issues

### Issue: "Security group blocking traffic"
**Symptoms:**
```
Connection refused when accessing Grafana or Prometheus
```

**Diagnosis:**
```bash
# Check security group ingress rules
aws ec2 describe-security-groups \
  --group-ids <security-group-id> \
  --query 'SecurityGroups[0].IpPermissions'

# Test port connectivity from local machine
telnet <instance-public-ip> 3000
nc -zv <instance-public-ip> 9090
```

**Solution:**
```bash
# Add ingress rule
aws ec2 authorize-security-group-ingress \
  --group-id sg-12345678 \
  --protocol tcp \
  --port 3000 \
  --cidr 0.0.0.0/0  # Restrict in production!

# Or update via Terraform
# Edit security.tf and reapply
terraform apply
```

---

### Issue: "Unable to SSH to instances"
**Symptoms:**
```
ssh: connect to host timeout
ssh: Permission denied (publickey)
```

**Diagnosis:**
```bash
# Check instance has public IP
aws ec2 describe-instances --instance-ids <instance-id> \
  --query 'Reservations[0].Instances[0].[PublicIpAddress, State.Name]'

# Check security group allows SSH
aws ec2 describe-security-groups --group-ids sg-12345678 \
  --query 'SecurityGroups[0].IpPermissions[] | [?FromPort==`22`]'

# Verify key file permissions
ls -la monitoring-key.pem
# Should be 600 or 400
```

**Solution:**
```bash
# Fix key permissions
chmod 600 monitoring-key.pem

# Test SSH
ssh -v -i monitoring-key.pem ubuntu@<instance-ip>

# If key not found, regenerate
aws ec2 create-key-pair --key-name monitoring-key \
  --query 'KeyMaterial' > monitoring-key.pem
chmod 600 monitoring-key.pem

# Add SSH ingress rule if blocked
aws ec2 authorize-security-group-ingress \
  --group-id sg-12345678 \
  --protocol tcp \
  --port 22 \
  --cidr YOUR_IP/32  # Restrict to your IP!
```

---

### Issue: "DNS resolution fails"
**Symptoms:**
```bash
curl: (6) Could not resolve hostname
nslookup: command not found
```

**Diagnosis:**
```bash
# Test DNS
sudo systemctl status systemd-resolved
cat /etc/resolv.conf

# Check network config
ip route show
ip addr show
```

**Solution:**
```bash
# List available DNS servers
sudo systemctl restart systemd-resolved
sudo systemctl enable systemd-resolved

# Or configure manually
sudo tee /etc/resolv.conf << 'EOF'
nameserver 8.8.8.8
nameserver 1.1.1.1
EOF
```

---

## Performance Issues

### Issue: "Prometheus consuming high memory"
**Symptoms:**
```bash
top -p <prometheus-pid>
# Shows high %MEM usage
```

**Diagnosis:**
```bash
# Check storage usage
du -sh /var/lib/prometheus/

# Check retention settings
grep retention /etc/prometheus/prometheus.yml

# Check number of metrics
curl -s http://localhost:9090/api/v1/label/__name__/values | jq '. | length'

# Check active queries
curl -s http://localhost:9090/api/v1/status/runtimeinfo | jq '.data'
```

**Solution:**
```bash
# Option 1: Reduce retention period
# Edit terraform.tfvars
terraform apply -var='prometheus_retention_days=7'  # Reduced from 30

# Option 2: Increase Prometheus memory
# Edit instances.tf and increase instance type
terraform apply -var="instance_types={prometheus=\"t3.large\",grafana=\"t3.micro\",alertmanager=\"t3.micro\"}"

# Option 3: Disable unused scrape targets
sudo nano /etc/prometheus/prometheus.yml
# Comment out unused job_names
sudo systemctl reload prometheus
```

---

### Issue: "Grafana dashboard loading slow"
**Symptoms:**
```
Dashboard takes >5 seconds to load
Charts and graphs render slowly
```

**Diagnosis:**
```bash
# Check Grafana metrics
curl http://localhost:3000/api/metrics | grep grafana

# Check database queries
grep query /var/log/grafana/grafana.log | tail -20

# Monitor system resources
free -h
df -h
top -b -n 1 | head -10
```

**Solution:**
```bash
# Reduce dashboard refresh rate
# In UI: Dashboard → Panel → Refresh interval

# Optimize Prometheus queries
# Use rate() and aggregation
rate(prometheus_http_requests_total[5m])

# Increase instance size
terraform apply -var="instance_types={prometheus=\"t3.medium\",grafana=\"t3.small\",alertmanager=\"t3.micro\"}"

# Clear Grafana cache
sudo systemctl stop grafana-server
sudo rm -f /var/lib/grafana/grafana.db
sudo systemctl start grafana-server
```

---

## Data & State Issues

### Issue: "Terraform state locked"
**Symptoms:**
```
Error acquiring the state lock: resource is already in use
```

**Diagnosis:**
```bash
# Check lock in DynamoDB
aws dynamodb scan --table-name terraform-locks

# Check who owns the lock
aws dynamodb scan --table-name terraform-locks \
  --query 'Items[] | [].[LockID, Info]'
```

**Solution:**
```bash
# Wait for lock to release (usually auto-releases)

# Force unlock (carefully!)
LOCK_ID=$(aws dynamodb scan --table-name terraform-locks \
  --query 'Items[0].LockID.S' --output text)

terraform force-unlock $LOCK_ID

# Prevent future issues: use remote execution
# Use Terraform Cloud or Terraform Enterprise
```

---

### Issue: "Prometheus data lost"
**Symptoms:**
```
Metrics disappeared after restart
Time series gaps in dashboards
```

**Diagnosis:**
```bash
# Check storage
ls -la /var/lib/prometheus/

# Check for corruption
sudo prometheus --storage.tsdb.path=/var/lib/prometheus/ --tsdb.analyze=/var/lib/prometheus/

# Check recent writes
find /var/lib/prometheus -mtime -1 -ls
```

**Solution:**
```bash
# Backup before troubleshooting
sudo cp -r /var/lib/prometheus /var/lib/prometheus.backup

# Repair database
sudo systemctl stop prometheus
sudo promtool tsdb repair /var/lib/prometheus
sudo systemctl start prometheus

# Check if data recovered
curl -s http://localhost:9090/api/v1/query?query=up | jq '.data.result | length'
```

---

## Security Issues

### Issue: "Unauthorized access to Prometheus"
**Symptoms:**
```
Prometheus is publicly accessible without authentication
```

**Solution:**
```bash
# Install Prometheus auth proxy or use reverse proxy with auth
sudo apt-get install nginx

# Configure nginx to require authentication
sudo htpasswd -c /etc/nginx/.htpasswd admin

# Configure nginx config

# Restrict security group
aws ec2 revoke-security-group-ingress \
  --group-id sg-12345678 \
  --protocol tcp --port 9090 --cidr 0.0.0.0/0

# Allow only from VPC
aws ec2 authorize-security-group-ingress \
  --group-id sg-12345678 \
  --protocol tcp --port 9090 --cidr 10.0.0.0/16
```

---

### Issue: "Exposing sensitive data in metrics"
**Symptoms:**
```
Credentials or API keys visible in metrics
```

**Solution:**
```bash
# Review metric labels
curl -s http://localhost:9090/api/v1/label/__name__/values | sort

# Remove sensitive labels in Prometheus config
sudo nano /etc/prometheus/prometheus.yml
# Add metric_relabeling:
#   - action: drop
#     regex: "password|token|secret"
#     source_labels: [__name__]

sudo systemctl reload prometheus
```

---

## Getting Additional Help

### Logs to collect for debugging
```bash
# Prometheus logs
sudo journalctl -u prometheus -n 1000 > prometheus.log

# Grafana logs
sudo cat /var/log/grafana/grafana.log > grafana.log

# AlertManager logs
sudo journalctl -u alertmanager -n 1000 > alertmanager.log

# System logs
dmesg | tail -100 > system.log

# Network info
netstat -tulpn > network.log

# Terraform state
terraform show > state_backup.txt
```

### Contact Support
- **AWS Support**: https://console.aws.amazon.com/support/
- **Prometheus Issues**: https://github.com/prometheus/prometheus/issues
- **Grafana Support**: https://grafana.com/support/

---

**Last Updated**: April 2026  
**Version**: 1.0  
**Last Reviewed**: April 2026
