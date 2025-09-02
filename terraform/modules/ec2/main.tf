# EC2 Module for DefectDojo
# This module creates EC2 instances optimized for DefectDojo deployment

# Data source to get the latest Ubuntu AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Data source to get default VPC subnets
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [var.vpc_id]
  }

  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}

# IAM role for EC2 instances
resource "aws_iam_role" "defectdojo_ec2_role" {
  name = "${var.project_name}-defectdojo-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

# IAM policy for EC2 instances (minimal permissions)
resource "aws_iam_role_policy" "defectdojo_ec2_policy" {
  name = "${var.project_name}-defectdojo-ec2-policy"
  role = aws_iam_role.defectdojo_ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::${var.project_name}-defectdojo-uploads",
          "arn:aws:s3:::${var.project_name}-defectdojo-uploads/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:GetParametersByPath"
        ]
        Resource = "arn:aws:ssm:*:*:parameter/${var.project_name}/*"
      }
    ]
  })
}

# Instance profile
resource "aws_iam_instance_profile" "defectdojo_profile" {
  name = "${var.project_name}-defectdojo-profile"
  role = aws_iam_role.defectdojo_ec2_role.name

  tags = var.tags
}

# Key pair for SSH access
resource "aws_key_pair" "defectdojo_key" {
  key_name   = "${var.project_name}-defectdojo-key"
  public_key = var.ssh_public_key

  tags = var.tags
}

# Launch template for DefectDojo instances
resource "aws_launch_template" "defectdojo" {
  name_prefix   = "${var.project_name}-defectdojo-"
  image_id      = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  key_name      = aws_key_pair.defectdojo_key.key_name

  vpc_security_group_ids = var.security_group_ids

  iam_instance_profile {
    name = aws_iam_instance_profile.defectdojo_profile.name
  }

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    project_name = var.project_name
  }))

  tag_specifications {
    resource_type = "instance"
    tags = merge(var.tags, {
      Name = "${var.project_name}-defectdojo"
      Type = "DefectDojo Server"
    })
  }

  tag_specifications {
    resource_type = "volume"
    tags = merge(var.tags, {
      Name = "${var.project_name}-defectdojo-volume"
    })
  }

  tags = var.tags
}

# Single EC2 instance for DefectDojo
resource "aws_instance" "defectdojo" {
  launch_template {
    id      = aws_launch_template.defectdojo.id
    version = "$Latest"
  }

  subnet_id = data.aws_subnets.default.ids[0]

  tags = merge(var.tags, {
    Name = "${var.project_name}-defectdojo"
    Type = "DefectDojo Server"
  })
}

# S3 bucket for DefectDojo file uploads
resource "aws_s3_bucket" "defectdojo_uploads" {
  bucket = "${var.project_name}-defectdojo-uploads"

  tags = merge(var.tags, {
    Name    = "${var.project_name}-defectdojo-uploads"
    Purpose = "DefectDojo file uploads"
  })
}

resource "aws_s3_bucket_versioning" "defectdojo_uploads" {
  bucket = aws_s3_bucket.defectdojo_uploads.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_encryption" "defectdojo_uploads" {
  bucket = aws_s3_bucket.defectdojo_uploads.id

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "AES256"
      }
    }
  }
}

resource "aws_s3_bucket_public_access_block" "defectdojo_uploads" {
  bucket = aws_s3_bucket.defectdojo_uploads.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
