variable "name" {
  description = "Globally unique bucket name."
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN for encryption."
  type        = string
}

variable "log_bucket" {
  description = "Existing bucket for access logs."
  type        = string
}

variable "noncurrent_version_days" {
  description = "Days to keep old object versions."
  type        = number
  default     = 90
}
