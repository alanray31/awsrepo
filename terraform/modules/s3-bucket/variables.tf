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

variable "replication_role_arn" {
  description = "IAM role ARN that S3 uses for replication, with access to both buckets and both KMS keys."
  type        = string
}

variable "replica_bucket_arn" {
  description = "ARN of an existing versioned replica bucket, preferably in another region."
  type        = string
}

variable "replica_kms_key_arn" {
  description = "KMS key ARN in the replica bucket's region."
  type        = string
}
