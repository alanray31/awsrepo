output "instance_id" {
  description = "Instance ID."
  value       = aws_instance.this.id
}

output "security_group_id" {
  description = "Security group ID."
  value       = aws_security_group.this.id
}
