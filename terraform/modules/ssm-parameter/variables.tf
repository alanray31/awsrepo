variable "name" {
  description = "Fully qualified parameter name, starting with a slash."
  type        = string

  validation {
    condition     = can(regex("^/[A-Za-z0-9_./-]+$", var.name))
    error_message = "The name must start with / and contain only letters, digits, and _ . / - characters."
  }
}

variable "description" {
  description = "Purpose of the parameter."
  type        = string
}

variable "value" {
  description = "Non-sensitive value. It is stored in plain text in SSM and in Terraform state; use Secrets Manager for secrets."
  type        = string
}
