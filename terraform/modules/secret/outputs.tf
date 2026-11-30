output "arn" {
  description = "Secret ARN."
  value       = aws_secretsmanager_secret.this.arn
}
