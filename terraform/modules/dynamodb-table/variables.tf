variable "name" {
  description = "Table name."
  type        = string
}

variable "hash_key" {
  description = "Partition key name. It must be a string attribute."
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN for encryption."
  type        = string
}
