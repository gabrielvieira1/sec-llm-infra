# Outputs for sec-llm-infra

output "defectdojo_url" {
  description = "URL to access DefectDojo application"
  value       = "http://${module.ec2.instance_public_ip}:8080"
}

output "instance_public_ip" {
  description = "Public IP of the DefectDojo instance"
  value       = module.ec2.instance_public_ip
}

output "instance_private_ip" {
  description = "Private IP of the DefectDojo instance"
  value       = module.ec2.instance_private_ip
}

output "ssh_key_name" {
  description = "Name of the SSH key pair"
  value       = module.ec2.key_pair_name
}

output "s3_uploads_bucket" {
  description = "S3 bucket for DefectDojo file uploads"
  value       = module.ec2.s3_bucket_name
}

output "security_group_ids" {
  description = "Security group IDs created"
  value = {
    web      = module.security.defectdojo_web_sg_id
    database = module.security.database_sg_id
    redis    = module.security.redis_sg_id
  }
}

output "ssh_connection" {
  description = "SSH connection command"
  value       = "ssh -i ~/.ssh/your-private-key ubuntu@${module.ec2.instance_public_ip}"
}

output "next_steps" {
  description = "Next steps for deployment"
  value       = <<-EOT
    Next steps to complete your DefectDojo deployment:
    
    1. Connect via SSH:
       ssh -i ~/.ssh/your-private-key ubuntu@${module.ec2.instance_public_ip}
    
    2. Use Ansible to configure DefectDojo:
       cd /path/to/your/ansible
       ansible-playbook playbooks/defectdojo.yml
    
    3. Access DefectDojo at: http://${module.ec2.instance_public_ip}:8080
    
    Note: Instance may take 5-10 minutes to fully initialize.
  EOT
}
