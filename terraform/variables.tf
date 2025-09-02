# Variables for sec-llm-infra

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "sec-llm-infra"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "ssh_public_key" {
  description = "Public SSH key for accessing instances"
  type        = string
}

variable "ssh_allowed_cidrs" {
  description = "CIDR blocks allowed for SSH access"
  type        = list(string)
  default     = ["10.0.0.0/8"] # Restrict to private networks by default
}

variable "web_allowed_cidrs" {
  description = "CIDR blocks allowed for web access"
  type        = list(string)
  default     = ["0.0.0.0/0"] # Open to internet - adjust as needed
}

variable "instance_type" {
  description = "EC2 instance type for DefectDojo"
  type        = string
  default     = "t3.medium"
}
