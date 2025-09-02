output "defectdojo_web_sg_id" {
  description = "ID of the DefectDojo web security group"
  value       = aws_security_group.defectdojo_web.id
}

output "database_sg_id" {
  description = "ID of the database security group"
  value       = aws_security_group.database.id
}

output "redis_sg_id" {
  description = "ID of the Redis security group"
  value       = aws_security_group.redis.id
}
