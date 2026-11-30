output "id" {
  description = "API ID."
  value       = aws_apigatewayv2_api.this.id
}

output "endpoint" {
  description = "API endpoint URL."
  value       = aws_apigatewayv2_api.this.api_endpoint
}
