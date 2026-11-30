variable "name" {
  description = "Budget name."
  type        = string
}

variable "monthly_limit_usd" {
  description = "Monthly limit in USD."
  type        = number
}

variable "notification_emails" {
  description = "Email addresses to notify. Keep them in untracked tfvars; they are stored in Terraform state."
  type        = list(string)
}
