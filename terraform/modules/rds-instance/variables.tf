variable "identifier" {
  description = "Database identifier."
  type        = string
}

variable "engine_version" {
  description = "PostgreSQL version, including the major version, such as 17.6."
  type        = string
}

variable "instance_class" {
  description = "Instance class. This affects cost."
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage" {
  description = "Storage in GiB."
  type        = number
  default     = 20
}

variable "username" {
  description = "Master username. RDS manages the password in Secrets Manager."
  type        = string
}

variable "subnet_group_name" {
  description = "Private DB subnet group name."
  type        = string
}

variable "security_group_ids" {
  description = "Security group IDs."
  type        = list(string)
}

variable "kms_key_arn" {
  description = "KMS key ARN for storage, Performance Insights, and the master password."
  type        = string
}

variable "monitoring_role_arn" {
  description = "IAM role ARN for Enhanced Monitoring."
  type        = string
}
