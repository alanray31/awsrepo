variable "name" {
  description = "Name prefix."
  type        = string
}

variable "cidr_block" {
  description = "VPC CIDR block."
  type        = string
}

variable "private_subnets" {
  description = "Private subnet CIDR blocks, keyed by availability zone."
  type        = map(string)
}

variable "kms_key_arn" {
  description = "KMS key ARN for flow logs. Its policy must allow CloudWatch Logs."
  type        = string
}

variable "flow_log_role_arn" {
  description = "IAM role ARN that VPC Flow Logs uses to write logs."
  type        = string
}
