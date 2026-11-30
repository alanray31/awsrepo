output "endpoint" {
  description = "Database endpoint."
  value       = aws_db_instance.this.endpoint
}

output "master_secret_arn" {
  description = "ARN of the secret that RDS manages for the master password."
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
