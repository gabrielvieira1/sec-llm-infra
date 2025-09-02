# Main Terraform Configuration for sec-llm-infra
# Single environment setup using existing S3 backend

# AWS Provider configuration
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = var.project_name
      ManagedBy = "Terraform"
      Owner     = "DevOps Team"
    }
  }
}

# Data source to get default VPC
data "aws_vpc" "default" {
  default = true
}

# Local values for common configurations
locals {
  common_tags = {
    Project   = var.project_name
    ManagedBy = "Terraform"
    CreatedAt = timestamp()
  }
}

# Security Groups Module
module "security" {
  source = "./modules/security"

  project_name      = var.project_name
  vpc_id            = data.aws_vpc.default.id
  ssh_allowed_cidrs = var.ssh_allowed_cidrs
  web_allowed_cidrs = var.web_allowed_cidrs
  tags              = local.common_tags
}

# EC2 Module for DefectDojo
module "ec2" {
  source = "./modules/ec2"

  project_name       = var.project_name
  vpc_id             = data.aws_vpc.default.id
  security_group_ids = [module.security.defectdojo_web_sg_id]
  ssh_public_key     = var.ssh_public_key
  instance_type      = var.instance_type
  tags               = local.common_tags
}


