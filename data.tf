// ============================================================================
// Data Sources for Monitoring Stack
// ============================================================================

# Fetch available availability zones in the region
data "aws_availability_zones" "available" {
  state = "available"
}

# Fetch the current AWS account information
data "aws_caller_identity" "current" {}

# Fetch the current AWS region
data "aws_region" "current" {}
