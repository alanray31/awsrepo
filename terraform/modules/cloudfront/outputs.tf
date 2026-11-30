output "id" {
  description = "Distribution ID."
  value       = aws_cloudfront_distribution.this.id
}

output "arn" {
  description = "Distribution ARN."
  value       = aws_cloudfront_distribution.this.arn
}

output "domain_name" {
  description = "CloudFront domain name."
  value       = aws_cloudfront_distribution.this.domain_name
}

output "hosted_zone_id" {
  description = "Hosted zone ID for Route 53 aliases."
  value       = aws_cloudfront_distribution.this.hosted_zone_id
}
