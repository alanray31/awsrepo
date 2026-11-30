variable "name" {
  description = "Topic name."
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN. Its policy must allow any AWS services that publish to the topic."
  type        = string
}
