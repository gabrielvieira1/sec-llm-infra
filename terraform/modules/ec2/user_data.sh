#!/bin/bash

# User Data Script for DefectDojo EC2 Instance
# This script prepares the instance for Ansible configuration

set -e

# Update system
apt-get update -y
apt-get upgrade -y

# Install required packages for Ansible
apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    curl \
    wget \
    git \
    htop \
    unzip \
    awscli

# Install Docker (required for DefectDojo)
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh
usermod -aG docker ubuntu

# Install Docker Compose
curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Create directory for DefectDojo
mkdir -p /opt/defectdojo
chown ubuntu:ubuntu /opt/defectdojo

# Create directory for logs
mkdir -p /var/log/defectdojo
chown ubuntu:ubuntu /var/log/defectdojo

# Install CloudWatch agent for monitoring
wget https://s3.amazonaws.com/amazoncloudwatch-agent/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb
dpkg -i -E ./amazon-cloudwatch-agent.deb

# Create a marker file to indicate user data completion
touch /opt/user-data-complete
chown ubuntu:ubuntu /opt/user-data-complete

# Signal that the instance is ready
/opt/aws/bin/cfn-signal -e $? --stack ${project_name} --region $(curl -s http://169.254.169.254/latest/meta-data/placement/region) --resource AutoScalingGroup || true

# Reboot to ensure all changes take effect
echo "User data script completed successfully"
reboot
