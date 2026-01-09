################################################################################
# Platform Engineering MVP - Bootstrap Infrastructure
#
# This module provisions the foundational AWS infrastructure:
# - VPC with public, private, and intra subnets across 3 AZs
# - EKS cluster with managed node groups
# - IRSA roles for platform components
################################################################################

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
      Owner       = "platform-team"
    }
  }

  access_key = var.access_key
  secret_key = var.secret_key
}

################################################################################
# Data Sources
################################################################################

data "aws_availability_zones" "available" {
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

data "aws_caller_identity" "current" {}

################################################################################
# Local Values
################################################################################

locals {
  name = "${var.project_name}-${var.environment}"
  azs  = slice(data.aws_availability_zones.available.names, 0, var.availability_zones_count)

  tags = merge(
    var.tags,
    {
      Blueprint   = "platform-engineering-mvp"
      GithubRepo  = "control_plane_iac"
    }
  )
}
