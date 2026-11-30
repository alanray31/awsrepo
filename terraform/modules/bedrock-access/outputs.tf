output "policy_arn" {
  description = "Policy ARN to attach to the application role."
  value       = aws_iam_policy.this.arn
}
