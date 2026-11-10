output "site_bucket" {
  value = aws_s3_bucket.site_bucket.id
}
output "photo_bucket" {
  value = aws_s3_bucket.photo_bucket.id
}
output "inventory_table" {
  value = aws_dynamodb_table.inventory.name
}
output "api_url" {
  value = aws_apigatewayv2_api.api.api_endpoint
}
output "distribution_id" {
  value = aws_cloudfront_distribution.distribution.id
}
output "cloudfront_domain" {
  value = aws_cloudfront_distribution.distribution.domain_name
}
output "function_name" {
  value = aws_lambda_function.api_function.function_name
}
