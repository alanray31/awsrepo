output "inventory_table" {
  value = aws_dynamodb_table.inventory.name
}
output "api_url" {
  value = aws_apigatewayv2_api.api.api_endpoint
}
output "webhook_url" {
  value = "${aws_apigatewayv2_api.api.api_endpoint}/stripe/webhook"
}
output "function_name" {
  value = aws_lambda_function.api_function.function_name
}
output "alert_topic_arn" {
  value = aws_sns_topic.alert_topic.arn
}
