// ============================================================================
// VPC & Networking Resources
// ============================================================================

# VPC for monitoring infrastructure
resource "aws_vpc" "monitoring" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.environment}-monitoring-vpc"
  }
}

# Public subnets for monitoring components
resource "aws_subnet" "public" {
  count                   = var.subnet_count
  vpc_id                  = aws_vpc.monitoring.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.environment}-public-subnet-${count.index + 1}"
  }

  depends_on = [aws_vpc.monitoring]
}

# Internet Gateway for public internet access
resource "aws_internet_gateway" "monitoring" {
  vpc_id = aws_vpc.monitoring.id

  tags = {
    Name = "${var.environment}-monitoring-igw"
  }

  depends_on = [aws_vpc.monitoring]
}

# Public Route Table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.monitoring.id

  route {
    cidr_block      = "0.0.0.0/0"
    gateway_id      = aws_internet_gateway.monitoring.id
  }

  tags = {
    Name = "${var.environment}-public-rt"
  }

  depends_on = [aws_internet_gateway.monitoring]
}

# Route table associations for public subnets
resource "aws_route_table_association" "public" {
  count          = var.subnet_count
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# Elastic IPs for NAT (optional - for outbound access from private subnets if needed)
resource "aws_eip" "nat" {
  count  = 0  # Set to 1 if NAT gateway needed
  domain = "vpc"

  tags = {
    Name = "${var.environment}-nat-eip"
  }

  depends_on = [aws_internet_gateway.monitoring]
}

# Network ACLs (optional - for fine-grained network control)
resource "aws_network_acl" "monitoring" {
  vpc_id = aws_vpc.monitoring.id

  # Allow all inbound traffic from VPC
  ingress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = var.vpc_cidr
    from_port  = 0
    to_port    = 0
  }

  # Allow all outbound traffic
  egress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  tags = {
    Name = "${var.environment}-monitoring-nacl"
  }

  depends_on = [aws_vpc.monitoring]
}
