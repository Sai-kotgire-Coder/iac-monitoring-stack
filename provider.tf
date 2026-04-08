// ============================================================================
// Terraform Configuration & AWS Provider Setup
// ============================================================================

terraform {
  required_version = ">= 1.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Backend configuration for state management
  # Uses S3 + DynamoDB for remote state with locking
  backend "s3" {
    bucket         = "terraform-state-monitoring"
    key            = "prod/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}

# AWS Provider Configuration
provider "aws" {
  region = var.region

  # Default tags applied to all resources
  default_tags {
    tags = {
      Project     = "IaC-Monitoring-Stack"
      Environment = var.environment
      ManagedBy   = "Terraform"
      CreatedAt   = timestamp()
    }
  }
}
