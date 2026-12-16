data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

locals {
  boundary_arn = "arn:aws:iam::${var.expected_account_id}:policy/ia462-prowler-scan-boundary"
  scan_policy  = jsondecode(file("${path.module}/../policies/scanner-boundary.json"))
}

resource "aws_iam_role" "scanner" {
  name                 = "ia462-prowler-scan"
  description          = "Temporary read-only EC2/VPC metadata scanning for IA462"
  max_session_duration = 3600
  permissions_boundary = local.boundary_arn
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { AWS = var.trusted_principal_arn }
    }]
  })
  lifecycle {
    precondition {
      condition     = split(":", var.trusted_principal_arn)[4] == var.expected_account_id
      error_message = "The trusted principal must belong to this sandbox account."
    }
  }
}

# The root/bootstrap administrator owns the boundary. The deployer cannot change
# or remove it, so editing this inline policy cannot expand the scanner's access.
resource "aws_iam_role_policy" "scanner" {
  name   = "ia462-prowler-network-read"
  role   = aws_iam_role.scanner.id
  policy = jsonencode(local.scan_policy)
}

resource "aws_vpc" "sandbox" {
  cidr_block           = "172.28.0.0/24"
  enable_dns_support   = false
  enable_dns_hostnames = false
  tags                 = { Name = "ia462-prowler-isolated" }
}

# No instances, ENIs, subnets, internet gateway, NAT gateway or public IPs.
# Explicitly remove the default outbound rule on this custom security group.
resource "aws_security_group" "demo" {
  name        = "ia462-prowler-demo"
  description = "Unattached group used only for a detect-remediate-rescan demonstration"
  vpc_id      = aws_vpc.sandbox.id
  # Own the complete rule set here. Explicit [] ensures remediation removes it.
  # Inline rules are authorized against the already project-tagged group.
  ingress = var.demo_public_ssh ? [{
    description      = "DEMO ONLY - remove for the fixed scan - no attached workloads"
    protocol         = "tcp"
    from_port        = 22
    to_port          = 22
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = []
    prefix_list_ids  = []
    security_groups  = []
    self             = false
  }] : []
  egress = []
  tags   = { Name = "ia462-prowler-demo" }
}
