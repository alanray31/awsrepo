variable "name" {
  description = "Instance name."
  type        = string
}

variable "ami_id" {
  description = "AMI ID."
  type        = string
}

variable "instance_type" {
  description = "Instance type. This affects cost."
  type        = string
  default     = "t3.micro"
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
  default     = 30
}

variable "egress_cidr_blocks" {
  description = "CIDR blocks the instance can reach over HTTPS. Session Manager needs a route to its endpoints."
  type        = list(string)
}
