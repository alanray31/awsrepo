import {
  to = aws_sns_topic.alert_topic
  id = "arn:aws:sns:us-east-1:856551316572:keytouch-cards-prod-AlertTopic-z9JGvLeWHnTu"
}

import {
  to = aws_apigatewayv2_api.api
  id = "x95spjuk36"
}

import {
  to = aws_lambda_function.api_function
  id = "keytouch-cards-prod-api"
}

import {
  to = aws_apigatewayv2_integration.api_integration
  id = "x95spjuk36/n9so7w1"
}

import {
  to = aws_lambda_permission.api_permission
  id = "keytouch-cards-prod-api/keytouch-cards-prod-ApiPermission-2x3i4BecSkL6"
}

import {
  to = aws_iam_role.api_role
  id = "keytouch-cards-prod-ApiRole-yeX7GyUHtxKd"
}

import {
  to = aws_iam_role_policy.api_role_application
  id = "keytouch-cards-prod-ApiRole-yeX7GyUHtxKd:application"
}

import {
  to = aws_apigatewayv2_stage.api_stage
  id = "x95spjuk36/$default"
}

import {
  to = aws_cloudwatch_metric_alarm.bad_signature_alarm
  id = "keytouch-cards-prod-BadSignatureAlarm-z3LDKHvIrt9M"
}

import {
  to = aws_cloudwatch_log_metric_filter.bad_signature_filter
  id = "/aws/lambda/keytouch-cards-prod-api:BadSignatureFilter-rVrmM6meXmCc"
}

import {
  to = aws_apigatewayv2_route.catalog_route
  id = "x95spjuk36/tg1crx8"
}

import {
  to = aws_cloudwatch_metric_alarm.error_alarm
  id = "keytouch-cards-prod-ErrorAlarm-vXAEIX0kXdyl"
}

import {
  to = aws_cloudwatch_log_metric_filter.error_filter
  id = "/aws/lambda/keytouch-cards-prod-api:ErrorFilter-aBB51tQEBNbq"
}

import {
  to = aws_dynamodb_table.inventory
  id = "keytouch-cards-prod-Inventory-CVXMF8F8GGXK"
}

import {
  to = aws_cloudwatch_metric_alarm.lambda_error_alarm
  id = "keytouch-cards-prod-LambdaErrorAlarm-TK3yetluQzQc"
}

import {
  to = aws_cloudwatch_log_group.log_group
  id = "/aws/lambda/keytouch-cards-prod-api"
}

import {
  to = aws_cloudwatch_metric_alarm.oversell_alarm
  id = "keytouch-cards-prod-OversellAlarm-OimWPf7zyccf"
}

import {
  to = aws_cloudwatch_log_metric_filter.oversell_filter
  id = "/aws/lambda/keytouch-cards-prod-api:OversellFilter-KFo3DXGVJoDG"
}

import {
  to = aws_apigatewayv2_route.post_route
  id = "x95spjuk36/by6nlz2"
}
