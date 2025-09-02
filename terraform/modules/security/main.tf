# Security Groups Module
# This module creates security groups with least privilege principle

# Security group for DefectDojo web application
resource "aws_security_group" "defectdojo_web" {
  name_prefix = "${var.project_name}-defectdojo-web-"
  vpc_id      = var.vpc_id

  description = "Security group for DefectDojo web application"

  # HTTP access from internet
  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = var.web_allowed_cidrs
    description = "HTTP access for DefectDojo"
  }

  # SSH access
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.ssh_allowed_cidrs
    description = "SSH access for administration"
  }

  # All outbound traffic for updates and external API calls
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "All outbound traffic"
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-defectdojo-web-sg"
    Type = "Web Security Group"
  })
}

# Security group for RDS database
resource "aws_security_group" "database" {
  name_prefix = "${var.project_name}-db-"
  vpc_id      = var.vpc_id

  description = "Security group for RDS database"

  # PostgreSQL access from DefectDojo instances only
  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.defectdojo_web.id]
    description     = "PostgreSQL access from DefectDojo"
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-db-sg"
    Type = "Database Security Group"
  })
}

# Security group for Redis cache
resource "aws_security_group" "redis" {
  name_prefix = "${var.project_name}-redis-"
  vpc_id      = var.vpc_id

  description = "Security group for Redis cache"

  # Redis access from DefectDojo instances only
  ingress {
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [aws_security_group.defectdojo_web.id]
    description     = "Redis access from DefectDojo"
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-redis-sg"
    Type = "Cache Security Group"
  })
}
