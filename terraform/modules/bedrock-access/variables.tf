variable "name" {
  description = "Policy name."
  type        = string
}

variable "model_arns" {
  description = "Exact foundation model or inference profile ARNs. Cross-region profiles also need the underlying model ARNs."
  type        = list(string)

  validation {
    condition     = length(var.model_arns) > 0 && alltrue([for arn in var.model_arns : startswith(arn, "arn:aws:bedrock:") && !strcontains(arn, "*")])
    error_message = "Provide at least one exact Bedrock ARN, without wildcards."
  }
}
