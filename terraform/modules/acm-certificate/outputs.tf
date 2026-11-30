output "arn" {
  description = "Certificate ARN. It cannot be used until the certificate is issued."
  value       = aws_acm_certificate.this.arn
}

output "validation_records" {
  description = "DNS records needed to issue the certificate."
  value       = aws_acm_certificate.this.domain_validation_options
}
