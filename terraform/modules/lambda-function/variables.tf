variable "name" {
  description = "Function name."
  type        = string
}

variable "role_arn" {
  description = "Execution role ARN."
  type        = string
}

variable "s3_bucket" {
  description = "Bucket that holds the deployment package."
  type        = string
}

variable "s3_key" {
  description = "Deployment package object key."
  type        = string
}

variable "s3_object_version" {
  description = "Deployment package version ID."
  type        = string
}

variable "handler" {
  description = "Function handler."
  type        = string
}

variable "runtime" {
  description = "Lambda runtime."
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN for environment variables and logs."
  type        = string
}

variable "code_signing_config_arn" {
  description = "Code signing configuration ARN."
  type        = string
}

variable "dead_letter_arn" {
  description = "SQS queue or SNS topic ARN for failed asynchronous events."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs."
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security group IDs."
  type        = list(string)
}

variable "environment" {
  description = "Non-sensitive environment variables. Pass secret ARNs, not secret values."
  type        = map(string)
  default     = {}
}

variable "memory_size" {
  description = "Memory in MB."
  type        = number
  default     = 256
}

variable "timeout" {
  description = "Timeout in seconds."
  type        = number
  default     = 10
}

variable "reserved_concurrency" {
  description = "Maximum concurrent executions. This also limits cost."
  type        = number
  default     = 5
}
