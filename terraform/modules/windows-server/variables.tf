variable "name" {
  description = "Server name."
  type        = string
}

variable "windows_version" {
  description = "Windows Server release year."
  type        = string
  default     = "2025"
}

variable "instance_type" {
  description = "Instance type. Windows licensing is included in the hourly price."
  type        = string
  default     = "t3.medium"
}

variable "subnet_id" {
  description = "Private subnet ID."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID."
  type        = string
}

variable "instance_profile_name" {
  description = "Instance profile with Session Manager permissions."
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN for the root volume."
  type        = string
}

variable "root_volume_size" {
  description = "Root volume size in GiB."
  type        = number
  default     = 50
}

variable "egress_cidr_blocks" {
  description = "CIDR blocks the server can reach over HTTPS."
  type        = list(string)
}
