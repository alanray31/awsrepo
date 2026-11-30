variable "aws_account_id" {
  description = "The only AWS account this configuration may use."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "The account ID must be 12 digits."
  }
}

variable "aws_region" {
  description = "AWS region."
  type        = string
  default     = "us-east-1"
}

variable "state_bucket_name" {
  description = "Existing S3 state bucket. This configuration reads it but does not manage it."
  type        = string
}

variable "github_repository" {
  description = "GitHub repository in owner/name form."
  type        = string
}

variable "github_subject_prefix" {
  description = "Immutable OIDC subject prefix from: gh api repos/OWNER/REPO/actions/oidc/customization/sub"
  type        = string

  validation {
    condition     = can(regex("^repo:[^*?@/]+@[0-9]+/[^*?@/]+@[0-9]+$", var.github_subject_prefix))
    error_message = "Use the immutable format repo:owner@ID/name@ID, without wildcards."
  }
}
