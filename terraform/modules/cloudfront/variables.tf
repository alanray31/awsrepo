variable "name" {
  description = "Distribution name."
  type        = string
}

variable "aliases" {
  description = "Custom domain names."
  type        = list(string)
}

variable "origin_domain_name" {
  description = "Regional domain name of a private S3 bucket. Its policy must allow this distribution."
  type        = string
}

variable "certificate_arn" {
  description = "Issued ACM certificate ARN in us-east-1."
  type        = string
}

variable "waf_log_destination_arn" {
  description = "ARN for WAF logs. The log group, bucket, or Firehose stream name must start with aws-waf-logs-."
  type        = string
}

variable "log_bucket_domain_name" {
  description = "Domain name of a log bucket that allows ACLs."
  type        = string
}

variable "allowed_countries" {
  description = "Two-letter codes of countries allowed to view the site."
  type        = list(string)
}

variable "failover_origin_domain_name" {
  description = "Regional domain name of a private replica bucket, ideally in another region. Its policy must allow this distribution."
  type        = string
}
