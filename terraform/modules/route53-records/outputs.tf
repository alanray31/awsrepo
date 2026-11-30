output "fqdns" {
  description = "Record names."
  value       = [for record in aws_route53_record.alias : record.fqdn]
}
