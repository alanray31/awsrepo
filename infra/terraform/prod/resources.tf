# __generated__ by Terraform
# Please review these resources and move them into your main configuration files.

# __generated__ by Terraform from "keytouch-cards-prod-api/keytouch-cards-prod-ApiPermission-2x3i4BecSkL6"
resource "aws_lambda_permission" "api_permission" {
  lifecycle {
    prevent_destroy = true
  }

  action                   = "lambda:InvokeFunction"
  event_source_token       = null
  function_name            = "keytouch-cards-prod-api"
  function_url_auth_type   = null
  invoked_via_function_url = null
  principal                = "apigateway.amazonaws.com"
  principal_org_id         = null
  qualifier                = null
  region                   = "us-east-1"
  source_account           = null
  source_arn               = "arn:aws:execute-api:us-east-1:856551316572:x95spjuk36/*/*"
  statement_id             = "keytouch-cards-prod-ApiPermission-2x3i4BecSkL6"
}

# __generated__ by Terraform from "x95spjuk36/by6nlz2"
resource "aws_apigatewayv2_route" "post_route" {
  lifecycle {
    prevent_destroy = true
  }

  api_id                              = "x95spjuk36"
  api_key_required                    = false
  authorization_scopes                = []
  authorization_type                  = "NONE"
  authorizer_id                       = null
  model_selection_expression          = null
  operation_name                      = null
  region                              = "us-east-1"
  request_models                      = {}
  route_key                           = "POST /{proxy+}"
  route_response_selection_expression = null
  target                              = "integrations/n9so7w1"
}

# __generated__ by Terraform from "keytouch-cards-prod-ApiRole-yeX7GyUHtxKd:application"
resource "aws_iam_role_policy" "api_role_application" {
  lifecycle {
    prevent_destroy = true
  }

  name = "application"
  policy = jsonencode({
    Statement = [{
      Action   = ["dynamodb:GetItem", "dynamodb:Scan", "dynamodb:UpdateItem"]
      Effect   = "Allow"
      Resource = "arn:aws:dynamodb:us-east-1:856551316572:table/keytouch-cards-prod-Inventory-CVXMF8F8GGXK"
      }, {
      Action   = ["secretsmanager:GetSecretValue"]
      Effect   = "Allow"
      Resource = ["arn:aws:secretsmanager:us-east-1:856551316572:secret:keytouch/prod/stripe-secret-key-??????", "arn:aws:secretsmanager:us-east-1:856551316572:secret:keytouch/prod/stripe-webhook-secret-??????"]
      }, {
      Action   = ["bedrock:InvokeModel"]
      Effect   = "Allow"
      Resource = ["arn:aws:bedrock:*::foundation-model/amazon.nova-lite-v1:0", "arn:aws:bedrock:us-east-1:856551316572:inference-profile/*"]
      }, {
      Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
      Effect   = "Allow"
      Resource = "arn:aws:logs:us-east-1:856551316572:log-group:/aws/lambda/keytouch-cards-prod-api:*:*"
    }]
    Version = "2012-10-17"
  })
  role = "keytouch-cards-prod-ApiRole-yeX7GyUHtxKd"
}

# __generated__ by Terraform from "x95spjuk36/$default"
resource "aws_apigatewayv2_stage" "api_stage" {
  lifecycle {
    prevent_destroy = true
  }

  api_id                = "x95spjuk36"
  auto_deploy           = true
  client_certificate_id = null
  description           = null
  name                  = "$default"
  region                = "us-east-1"
  stage_variables       = {}
  tags = {
    app = "keytouch-cards"
    env = "prod"
  }
  tags_all = {
    app = "keytouch-cards"
    env = "prod"
  }
  default_route_settings {
    data_trace_enabled       = false
    detailed_metrics_enabled = false
    throttling_burst_limit   = 40
    throttling_rate_limit    = 20
  }
}

# __generated__ by Terraform from "/aws/lambda/keytouch-cards-prod-api:OversellFilter-KFo3DXGVJoDG"
resource "aws_cloudwatch_log_metric_filter" "oversell_filter" {
  lifecycle {
    prevent_destroy = true
    # AWS omits Unit; provider defaults to None, which would cause an update.
    ignore_changes = [metric_transformation[0].unit]
  }

  apply_on_transformed_logs = false
  log_group_name            = "/aws/lambda/keytouch-cards-prod-api"
  name                      = "OversellFilter-KFo3DXGVJoDG"
  pattern                   = "OVERSELL_RISK"
  region                    = "us-east-1"
  metric_transformation {
    default_value = "0"
    dimensions    = {}
    name          = "OversellRisk"
    namespace     = "KeytouchCards"
    unit          = null
    value         = "1"
  }
}

# __generated__ by Terraform
resource "aws_cloudwatch_metric_alarm" "error_alarm" {
  lifecycle {
    prevent_destroy = true
  }

  actions_enabled           = true
  alarm_actions             = ["arn:aws:sns:us-east-1:856551316572:keytouch-cards-prod-AlertTopic-z9JGvLeWHnTu"]
  alarm_description         = "Keytouch Cards API logged 3+ errors in 5 minutes (checkout, Stripe or webhook failures)."
  alarm_name                = "keytouch-cards-prod-ErrorAlarm-vXAEIX0kXdyl"
  comparison_operator       = "GreaterThanOrEqualToThreshold"
  dimensions                = {}
  evaluation_periods        = 1
  extended_statistic        = null
  insufficient_data_actions = []
  metric_name               = "AppErrors"
  namespace                 = "KeytouchCards"
  ok_actions                = []
  period                    = 300
  region                    = "us-east-1"
  statistic                 = "Sum"
  tags = {
    app = "keytouch-cards"
    env = "prod"
  }
  tags_all = {
    app = "keytouch-cards"
    env = "prod"
  }
  threshold           = 3
  threshold_metric_id = null
  treat_missing_data  = "notBreaching"
  unit                = null
}

# __generated__ by Terraform
resource "aws_cloudwatch_metric_alarm" "bad_signature_alarm" {
  lifecycle {
    prevent_destroy = true
  }

  actions_enabled           = true
  alarm_actions             = ["arn:aws:sns:us-east-1:856551316572:keytouch-cards-prod-AlertTopic-z9JGvLeWHnTu"]
  alarm_description         = "Stripe webhooks failing signature check - webhook secret mismatch or forged requests."
  alarm_name                = "keytouch-cards-prod-BadSignatureAlarm-z3LDKHvIrt9M"
  comparison_operator       = "GreaterThanOrEqualToThreshold"
  dimensions                = {}
  evaluation_periods        = 1
  extended_statistic        = null
  insufficient_data_actions = []
  metric_name               = "WebhookBadSignature"
  namespace                 = "KeytouchCards"
  ok_actions                = []
  period                    = 300
  region                    = "us-east-1"
  statistic                 = "Sum"
  tags = {
    app = "keytouch-cards"
    env = "prod"
  }
  tags_all = {
    app = "keytouch-cards"
    env = "prod"
  }
  threshold           = 3
  threshold_metric_id = null
  treat_missing_data  = "notBreaching"
  unit                = null
}

# __generated__ by Terraform
resource "aws_cloudwatch_metric_alarm" "oversell_alarm" {
  lifecycle {
    prevent_destroy = true
  }

  actions_enabled           = true
  alarm_actions             = ["arn:aws:sns:us-east-1:856551316572:keytouch-cards-prod-AlertTopic-z9JGvLeWHnTu"]
  alarm_description         = "A paid checkout could not be matched to its reserved card. Refund or fulfil manually."
  alarm_name                = "keytouch-cards-prod-OversellAlarm-OimWPf7zyccf"
  comparison_operator       = "GreaterThanOrEqualToThreshold"
  dimensions                = {}
  evaluation_periods        = 1
  extended_statistic        = null
  insufficient_data_actions = []
  metric_name               = "OversellRisk"
  namespace                 = "KeytouchCards"
  ok_actions                = []
  period                    = 300
  region                    = "us-east-1"
  statistic                 = "Sum"
  tags = {
    app = "keytouch-cards"
    env = "prod"
  }
  tags_all = {
    app = "keytouch-cards"
    env = "prod"
  }
  threshold           = 1
  threshold_metric_id = null
  treat_missing_data  = "notBreaching"
  unit                = null
}

# __generated__ by Terraform
resource "aws_cloudwatch_metric_alarm" "lambda_error_alarm" {
  lifecycle {
    prevent_destroy = true
  }

  actions_enabled     = true
  alarm_actions       = ["arn:aws:sns:us-east-1:856551316572:keytouch-cards-prod-AlertTopic-z9JGvLeWHnTu"]
  alarm_description   = "Keytouch Cards Lambda crashed (unhandled error or timeout)."
  alarm_name          = "keytouch-cards-prod-LambdaErrorAlarm-TK3yetluQzQc"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  dimensions = {
    FunctionName = "keytouch-cards-prod-api"
  }
  evaluation_periods        = 1
  extended_statistic        = null
  insufficient_data_actions = []
  metric_name               = "Errors"
  namespace                 = "AWS/Lambda"
  ok_actions                = []
  period                    = 300
  region                    = "us-east-1"
  statistic                 = "Sum"
  tags = {
    app = "keytouch-cards"
    env = "prod"
  }
  tags_all = {
    app = "keytouch-cards"
    env = "prod"
  }
  threshold           = 1
  threshold_metric_id = null
  treat_missing_data  = "notBreaching"
  unit                = null
}

# __generated__ by Terraform from "x95spjuk36/tg1crx8"
resource "aws_apigatewayv2_route" "catalog_route" {
  lifecycle {
    prevent_destroy = true
  }

  api_id                              = "x95spjuk36"
  api_key_required                    = false
  authorization_scopes                = []
  authorization_type                  = "NONE"
  authorizer_id                       = null
  model_selection_expression          = null
  operation_name                      = null
  region                              = "us-east-1"
  request_models                      = {}
  route_key                           = "GET /catalog"
  route_response_selection_expression = null
  target                              = "integrations/n9so7w1"
}

# __generated__ by Terraform from "/aws/lambda/keytouch-cards-prod-api"
resource "aws_cloudwatch_log_group" "log_group" {
  lifecycle {
    prevent_destroy = true
  }

  deletion_protection_enabled = false
  kms_key_id                  = null
  log_group_class             = "STANDARD"
  name                        = "/aws/lambda/keytouch-cards-prod-api"
  region                      = "us-east-1"
  retention_in_days           = 90
  skip_destroy                = false
  tags = {
    app = "keytouch-cards"
    env = "prod"
  }
  tags_all = {
    app = "keytouch-cards"
    env = "prod"
  }
}

# __generated__ by Terraform from "/aws/lambda/keytouch-cards-prod-api:ErrorFilter-aBB51tQEBNbq"
resource "aws_cloudwatch_log_metric_filter" "error_filter" {
  lifecycle {
    prevent_destroy = true
    # AWS omits Unit; provider defaults to None, which would cause an update.
    ignore_changes = [metric_transformation[0].unit]
  }

  apply_on_transformed_logs = false
  log_group_name            = "/aws/lambda/keytouch-cards-prod-api"
  name                      = "ErrorFilter-aBB51tQEBNbq"
  pattern                   = "\"[ERROR]\""
  region                    = "us-east-1"
  metric_transformation {
    default_value = "0"
    dimensions    = {}
    name          = "AppErrors"
    namespace     = "KeytouchCards"
    unit          = null
    value         = "1"
  }
}

# __generated__ by Terraform from "x95spjuk36"
resource "aws_apigatewayv2_api" "api" {
  lifecycle {
    prevent_destroy = true
  }

  api_key_selection_expression = "$request.header.x-api-key"
  body                         = null
  credentials_arn              = null
  description                  = null
  disable_execute_api_endpoint = false
  fail_on_warnings             = null
  ip_address_type              = "ipv4"
  name                         = "keytouch-cards-prod-api"
  protocol_type                = "HTTP"
  region                       = "us-east-1"
  route_key                    = null
  route_selection_expression   = "$request.method $request.path"
  tags = {
    app = "keytouch-cards"
    env = "prod"
  }
  tags_all = {
    app = "keytouch-cards"
    env = "prod"
  }
  target  = null
  version = null
  cors_configuration {
    allow_credentials = false
    allow_headers     = ["content-type"]
    allow_methods     = ["GET", "OPTIONS", "POST"]
    allow_origins     = ["https://keytouch.me", "https://www.keytouch.me"]
    expose_headers    = []
    max_age           = 600
  }
}

# __generated__ by Terraform from "/aws/lambda/keytouch-cards-prod-api:BadSignatureFilter-rVrmM6meXmCc"
resource "aws_cloudwatch_log_metric_filter" "bad_signature_filter" {
  lifecycle {
    prevent_destroy = true
    # AWS omits Unit; provider defaults to None, which would cause an update.
    ignore_changes = [metric_transformation[0].unit]
  }

  apply_on_transformed_logs = false
  log_group_name            = "/aws/lambda/keytouch-cards-prod-api"
  name                      = "BadSignatureFilter-rVrmM6meXmCc"
  pattern                   = "webhook_bad_signature"
  region                    = "us-east-1"
  metric_transformation {
    default_value = "0"
    dimensions    = {}
    name          = "WebhookBadSignature"
    namespace     = "KeytouchCards"
    unit          = null
    value         = "1"
  }
}

# __generated__ by Terraform
resource "aws_lambda_function" "api_function" {
  lifecycle {
    prevent_destroy = true
    # Keep the live code during adoption; AWS does not return its S3 source.
    # Remove these ignores when intentionally deploying a new Lambda release.
    ignore_changes = [s3_bucket, s3_key, s3_object_version]
  }

  architectures                      = ["arm64"]
  code_signing_config_arn            = null
  description                        = "Keytouch Cards prod API kt-prod-20261104-020600-ea4d2904"
  filename                           = null
  function_name                      = "keytouch-cards-prod-api"
  handler                            = "handler.handler"
  image_uri                          = null
  kms_key_arn                        = null
  layers                             = []
  memory_size                        = 256
  package_type                       = "Zip"
  publish                            = null
  publish_to                         = null
  region                             = "us-east-1"
  replace_security_groups_on_destroy = null
  replacement_security_group_ids     = null
  reserved_concurrent_executions     = -1
  role                               = "arn:aws:iam::856551316572:role/keytouch-cards-prod-ApiRole-yeX7GyUHtxKd"
  runtime                            = "python3.12"
  s3_bucket                          = "keytouch-cards-artifacts-856551316572-us-east-1"
  s3_key                             = "releases/prod/kt-prod-20261104-020600-ea4d2904/handler.zip"
  s3_object_version                  = null
  skip_destroy                       = false
  source_kms_key_arn                 = null
  tags = {
    app = "keytouch-cards"
    env = "prod"
  }
  tags_all = {
    app = "keytouch-cards"
    env = "prod"
  }
  timeout                              = 25
  use_resource_timeout_for_propagation = null
  environment {
    variables = {
      BEDROCK_MODEL_ID          = "amazon.nova-lite-v1:0"
      RELEASE_VERSION           = "kt-prod-20261104-020600-ea4d2904"
      RETURN_PATH               = "/cards/"
      SITE_ORIGIN               = "https://keytouch.me"
      STRIPE_SECRET_ARN         = "keytouch/prod/stripe-secret-key"
      STRIPE_WEBHOOK_SECRET_ARN = "keytouch/prod/stripe-webhook-secret"
      TABLE_NAME                = "keytouch-cards-prod-Inventory-CVXMF8F8GGXK"
    }
  }
  ephemeral_storage {
    size = 512
  }
  logging_config {
    application_log_level = null
    log_format            = "Text"
    log_group             = "/aws/lambda/keytouch-cards-prod-api"
    system_log_level      = null
  }
  tracing_config {
    mode = "PassThrough"
  }
}

# __generated__ by Terraform from "x95spjuk36/n9so7w1"
resource "aws_apigatewayv2_integration" "api_integration" {
  lifecycle {
    prevent_destroy = true
  }

  api_id                        = "x95spjuk36"
  connection_id                 = null
  connection_type               = "INTERNET"
  content_handling_strategy     = null
  credentials_arn               = null
  description                   = null
  integration_method            = "POST"
  integration_subtype           = null
  integration_type              = "AWS_PROXY"
  integration_uri               = "arn:aws:lambda:us-east-1:856551316572:function:keytouch-cards-prod-api"
  passthrough_behavior          = null
  payload_format_version        = "2.0"
  region                        = "us-east-1"
  request_parameters            = {}
  request_templates             = {}
  template_selection_expression = null
  timeout_milliseconds          = 29000
}

# __generated__ by Terraform
resource "aws_sns_topic" "alert_topic" {
  lifecycle {
    prevent_destroy = true
  }

  application_failure_feedback_role_arn    = null
  application_success_feedback_role_arn    = null
  application_success_feedback_sample_rate = 0
  archive_policy                           = null
  content_based_deduplication              = false
  delivery_policy                          = null
  display_name                             = "Keytouch Cards alerts"
  fifo_topic                               = false
  firehose_failure_feedback_role_arn       = null
  firehose_success_feedback_role_arn       = null
  firehose_success_feedback_sample_rate    = 0
  http_failure_feedback_role_arn           = null
  http_success_feedback_role_arn           = null
  http_success_feedback_sample_rate        = 0
  kms_master_key_id                        = null
  lambda_failure_feedback_role_arn         = null
  lambda_success_feedback_role_arn         = null
  lambda_success_feedback_sample_rate      = 0
  name                                     = "keytouch-cards-prod-AlertTopic-z9JGvLeWHnTu"
  policy = jsonencode({
    Id = "__default_policy_ID"
    Statement = [{
      Action = ["SNS:GetTopicAttributes", "SNS:SetTopicAttributes", "SNS:AddPermission", "SNS:RemovePermission", "SNS:DeleteTopic", "SNS:Subscribe", "SNS:ListSubscriptionsByTopic", "SNS:Publish"]
      Condition = {
        StringEquals = {
          "AWS:SourceOwner" = "856551316572"
        }
      }
      Effect = "Allow"
      Principal = {
        AWS = "*"
      }
      Resource = "arn:aws:sns:us-east-1:856551316572:keytouch-cards-prod-AlertTopic-z9JGvLeWHnTu"
      Sid      = "__default_statement_ID"
    }]
    Version = "2008-10-17"
  })
  region                           = "us-east-1"
  sqs_failure_feedback_role_arn    = null
  sqs_success_feedback_role_arn    = null
  sqs_success_feedback_sample_rate = 0
  tags = {
    app = "keytouch-cards"
    env = "prod"
  }
  tags_all = {
    app = "keytouch-cards"
    env = "prod"
  }
}

# __generated__ by Terraform from "keytouch-cards-prod-ApiRole-yeX7GyUHtxKd"
resource "aws_iam_role" "api_role" {
  lifecycle {
    prevent_destroy = true
  }

  assume_role_policy = jsonencode({
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
    Version = "2012-10-17"
  })
  description           = null
  force_detach_policies = false
  max_session_duration  = 3600
  name                  = "keytouch-cards-prod-ApiRole-yeX7GyUHtxKd"
  path                  = "/"
  permissions_boundary  = null
  tags = {
    app = "keytouch-cards"
    env = "prod"
  }
  tags_all = {
    app = "keytouch-cards"
    env = "prod"
  }
}

# __generated__ by Terraform from "keytouch-cards-prod-Inventory-CVXMF8F8GGXK"
resource "aws_dynamodb_table" "inventory" {
  lifecycle {
    prevent_destroy = true
  }

  billing_mode                = "PAY_PER_REQUEST"
  deletion_protection_enabled = true
  hash_key                    = "id"
  name                        = "keytouch-cards-prod-Inventory-CVXMF8F8GGXK"
  range_key                   = null
  read_capacity               = 0
  region                      = "us-east-1"
  restore_backup_arn          = null
  restore_date_time           = null
  restore_source_name         = null
  restore_source_table_arn    = null
  restore_to_latest_time      = null
  stream_enabled              = false
  table_class                 = "STANDARD"
  tags = {
    app = "keytouch-cards"
    env = "prod"
  }
  tags_all = {
    app = "keytouch-cards"
    env = "prod"
  }
  write_capacity = 0
  attribute {
    name = "id"
    type = "S"
  }
  point_in_time_recovery {
    enabled                 = true
    recovery_period_in_days = 35
  }
  server_side_encryption {
    enabled = true
  }
  ttl {
    attribute_name = null
    enabled        = false
  }
}
