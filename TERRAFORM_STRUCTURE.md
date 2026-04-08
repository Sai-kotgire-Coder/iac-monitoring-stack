# IaC Monitoring Stack - Terraform Files Organization

> This directory contains modular Terraform configuration files for the monitoring stack infrastructure.

## File Organization

Each `.tf` file has a specific purpose:

### Core Configuration
- **`provider.tf`** - AWS provider configuration and Terraform backend setup
- **`variables.tf`** - Input variables with validation rules
- **`outputs.tf`** - Output values for accessing created resources
- **`locals.tf`** - Local values computed internally
- **`data.tf`** - Data sources (availability zones, account info)

### Infrastructure Resources
- **`vpc.tf`** - VPC, subnets, Internet Gateway, route tables
- **`security.tf`** - Security groups and ingress/egress rules
- **`iam.tf`** - IAM roles, policies, and instance profiles
- **`instances.tf`** - EC2 instances for Prometheus, Grafana, AlertManager

### Legacy
- **`main.tf`** - Original monolithic configuration (for reference)

## File Breakdown

### Variables (variables.tf)
```hcl
- region                     # AWS region (default: us-east-1)
- environment               # Environment: dev/staging/prod
- vpc_cidr                  # VPC CIDR block
- ami_id                    # Ubuntu 22.04 LTS AMI ID
- instance_types            # Instance types for each component
- subnet_count              # Number of public subnets
- enable_monitoring_alerts  # Enable CloudWatch alarms
- alert_email              # Email for alerts
- prometheus_retention_days # Data retention period
- grafana_admin_password   # Grafana admin password
```

### Outputs (outputs.tf)
```hcl
- vpc_id, vpc_cidr                          # VPC information
- prometheus_url, grafana_url, alertmanager_url  # Service URLs
- prometheus_public_ip, grafana_public_ip, ...  # Elastic IPs
- monitoring credentials and quick access guide
```

## Deployment Steps

### 1. Prerequisites
```bash
# Install Terraform 1.0+
# Configure AWS credentials
aws configure

# Verify AWS credentials
aws sts get-caller-identity
```

### 2. Initialize Terraform
```bash
# Create S3 backend (one-time setup)
aws s3 mb s3://terraform-state-monitoring
aws s3api put-bucket-versioning \
  --bucket terraform-state-monitoring \
  --versioning-configuration Status=Enabled

# Create DynamoDB table for state locking
aws dynamodb create-table \
  --table-name terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5

# Initialize Terraform
terraform init
```

### 3. Plan Deployment
```bash
# Validate configuration
terraform validate

# Format check
terraform fmt -check

# Generate plan
terraform plan -out=tfplan
```

### 4. Apply Configuration
```bash
# Apply the plan
terraform apply tfplan

# Access outputs
terraform output quick_access_guide
```

### 5. Verify Deployment
```bash
# Check instance status
aws ec2 describe-instances \
  --filters "Name=tag:Project,Values=IaC-Monitoring-Stack" \
  --query 'Reservations[].Instances[].[InstanceId,State.Name,PublicIpAddress,Tags[?Key==`Name`].Value|[0]]'

# SSH into Prometheus
ssh -i key.pem ubuntu@<prometheus-public-ip>

# Verify Prometheus is running
curl http://localhost:9090/-/healthy
```

## Variable Customization

### Via Command Line
```bash
terraform apply \
  -var="region=us-west-2" \
  -var="environment=staging" \
  -var="alert_email=team@example.com"
```

### Via terraform.tfvars
```hcl
# terraform.tfvars
region           = "us-west-2"
environment      = "staging"
vpc_cidr         = "10.1.0.0/16"
alert_email      = "ops-team@example.com"
```

### Via Environment Variables
```bash
export TF_VAR_region="us-west-2"
export TF_VAR_environment="staging"
terraform plan
```

## Modifying Resources

### Change Instance Type
Edit `variables.tf` and update `instance_types`:
```hcl
variable "instance_types" {
  default = {
    prometheus   = "t3.large"      # Upgraded from t3.medium
    grafana      = "t3.small"
    alertmanager = "t3.micro"
  }
}
```

### Change Alarm Email
```bash
terraform apply -var="alert_email=new-email@example.com"
```

### Scale Up Subnets
```bash
terraform apply -var="subnet_count=3"
```

## Terraform Commands Reference

```bash
# Planning
terraform init          # Initialize terraform
terraform validate      # Check syntax
terraform fmt           # Format code
terraform plan          # Show changes
terraform plan -json    # JSON output for automation

# Apply Changes
terraform apply         # Apply without plan
terraform apply tfplan  # Apply saved plan

# Management
terraform state list    # List resources
terraform state show <resource>
terraform refresh       # Refresh state without changes
terraform import        # Import existing resources

# Destruction
terraform destroy       # Destroy all resources
terraform state rm      # Remove from state (keep infrastructure)
terraform taint         # Mark for recreation
terraform untaint       # Unmark
```

## State Management

### Local State
```bash
# For development only
terraform {
  backend "local" {
    path = "terraform.tfstate"
  }
}
```

### Remote State (S3)
Already configured in `provider.tf`:
```hcl
backend "s3" {
  bucket         = "terraform-state-monitoring"
  key            = "prod/terraform.tfstate"
  region         = "us-east-1"
  encrypt        = true
  dynamodb_table = "terraform-locks"
}
```

### Pull Latest State
```bash
terraform refresh
```

### View State
```bash
terraform state list
terraform state show aws_instance.prometheus
```

## Troubleshooting

### Backend Errors
```bash
# Reinitialize backend
terraform init -reconfigure

# View S3 state
aws s3 ls s3://terraform-state-monitoring/
```

### Locked State
```bash
# View locks in DynamoDB
aws dynamodb scan --table-name terraform-locks

# Force unlock (dangerous!)
terraform force-unlock <LOCK_ID>
```

### Dependency Issues
```bash
# Check for circular dependencies
terraform graph | grep -A 2 "digraph"

# View resource dependencies
terraform state show aws_instance.grafana | grep depends_on
```

## Best Practices

1. **Always use `terraform plan` before apply**
2. **Keep state file encrypted and backed up**
3. **Use meaningful variable values in terraform.tfvars**
4. **Tag all resources for cost tracking**
5. **Use workspaces for multiple environments**
6. **Version control all `.tf` files except `terraform.tfvars` (contains secrets)**
7. **Use `-var-file` for environment-specific variables**
8. **Regularly backup S3 state bucket**

## Workspace Management (Multiple Environments)

```bash
# Create workspaces
terraform workspace new dev
terraform workspace new staging
terraform workspace new prod

# List workspaces
terraform workspace list

# Switch workspace
terraform workspace select staging

# Plan for specific workspace
terraform plan -var-file=environments/staging.tfvars
```

## Cost Optimization

```bash
# Use t3 instances (burstable, lower cost)
# Use spot instances for non-critical components
# Monitor CloudWatch metrics

aws ec2 describe-instances \
  --instance-ids <instance-id> \
  --query 'Reservations[].Instances[].[InstanceType,State.Name,LaunchTime]'
```

## Integration Points

### GitHub Actions CI/CD
```yaml
name: Terraform Plan
on: [pull_request]
jobs:
  terraform:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: hashicorp/setup-terraform@v1
      - run: terraform plan
```

### GitOps with Terraform Cloud
```bash
# Connect to Terraform Cloud
terraform login

# Update backend
terraform {
  cloud {
    organization = "your-org"
    workspaces {
      name = "monitoring"
    }
  }
}
```

## Related Documentation
- [SETUP_GUIDE.md](../SETUP_GUIDE.md) - Infrastructure setup procedures
- [RESOURCES.md](../RESOURCES.md) - External learning resources
- [README.md](../README.md) - Project overview

---

**Last Updated**: April 2026  
**Version**: 2.0 (Modular Structure)  
**Terraform Version**: 1.0+  
**AWS Provider**: 5.0+
