variable "name" {
  description = "Secret name."
  type        = string
}

variable "description" {
  description = "Purpose of the secret."
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN for encryption."
  type        = string
}

variable "rotation_lambda_arn" {
  description = "Rotation function ARN. Secrets Manager must be allowed to invoke it."
  type        = string
}

variable "rotation_days" {
  description = "Days between rotations."
  type        = number
  default     = 30
}
