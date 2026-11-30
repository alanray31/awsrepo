variable "name" {
  description = "Role name."
  type        = string
}

variable "service_principals" {
  description = "AWS service principals that can assume the role."
  type        = list(string)
}

variable "policy_json" {
  description = "Least-privilege inline policy JSON."
  type        = string
}

variable "permissions_boundary_arn" {
  description = "Permissions boundary policy ARN."
  type        = string
}
