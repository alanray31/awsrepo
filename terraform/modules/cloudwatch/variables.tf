variable "log_group_name" {
  description = "Log group name."
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN. Its policy must allow CloudWatch Logs."
  type        = string
}

variable "alarm_topic_arn" {
  description = "SNS topic ARN for alarm notifications."
  type        = string
}

variable "alarms" {
  description = "Alarms that trigger when a metric's 5-minute sum reaches the threshold, keyed by name."
  type        = map(object({ namespace = string, metric_name = string, dimensions = map(string), threshold = number }))
  default     = {}
}
