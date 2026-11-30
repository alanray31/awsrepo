variable "name" {
  description = "Fully qualified parameter name, starting with a slash."
  type        = string

  validation {
    condition     = can(regex("^/[A-Za-z0-9_./-]+$", var.name))
    error_message = "The name must start with / and contain only letters, digits, and _ . / - characters."
  }

  # SSM rejects these only during apply, so check them before planning.
  validation {
    condition     = !can(regex("^/(aws|ssm)", lower(var.name)))
    error_message = "SSM reserves names that start with aws or ssm, in any letter case. This includes /awsrepo."
  }
}

variable "description" {
  description = "Purpose of the parameter."
  type        = string
}

variable "value" {
  description = "Non-sensitive value. SSM encrypts it, but Terraform state also stores it. Use Secrets Manager for secrets."
  type        = string
}

variable "kms_key_id" {
  description = "KMS key for encryption. The default AWS-managed key has no monthly charge; a customer managed key also needs KMS permissions."
  type        = string
  default     = "alias/aws/ssm"
}
