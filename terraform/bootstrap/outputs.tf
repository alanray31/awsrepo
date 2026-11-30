output "role_arns" {
  description = "Dev CI role ARNs, for the GitHub repository variables."
  value       = { for name, role in aws_iam_role.ci : name => role.arn }
}
