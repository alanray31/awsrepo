variable "name" {
  description = "API name."
  type        = string
}

variable "lambda_invoke_arn" {
  description = "Lambda invoke ARN."
  type        = string
}

variable "lambda_function_name" {
  description = "Lambda function name."
  type        = string
}

variable "route_keys" {
  description = "Routes, such as GET /items. All routes require IAM authorization."
  type        = set(string)
}

variable "kms_key_arn" {
  description = "KMS key ARN for access logs."
  type        = string
}

variable "throttling_rate_limit" {
  description = "Steady-state requests per second."
  type        = number
  default     = 10
}

variable "throttling_burst_limit" {
  description = "Burst request limit."
  type        = number
  default     = 20
}
