# __generated__ by Terraform
# Please review these resources and move them into your main configuration files.

# __generated__ by Terraform from "keytouch-cards-staging-photobucket-f0hyegl5dyo3"
resource "aws_s3_bucket_public_access_block" "photo_bucket" {
  lifecycle {
    prevent_destroy = true
  }

  block_public_acls       = true
  block_public_policy     = true
  bucket                  = "keytouch-cards-staging-photobucket-f0hyegl5dyo3"
  ignore_public_acls      = true
  region                  = "us-east-1"
  restrict_public_buckets = true
  skip_destroy            = null
}

# __generated__ by Terraform from "keytouch-cards-staging-ApiRole-obINduWAGnqs:read-staging-stripe-key"
resource "aws_iam_role_policy" "api_role_read-staging-stripe-key" {
  lifecycle {
    prevent_destroy = true
  }

  name = "read-staging-stripe-key"
  policy = jsonencode({
    Statement = [{
      Action   = "secretsmanager:GetSecretValue"
      Effect   = "Allow"
      Resource = "arn:aws:secretsmanager:us-east-1:856551316572:secret:keytouch/staging/stripe-secret-key-faohAa"
    }]
    Version = "2012-10-17"
  })
  role = "keytouch-cards-staging-ApiRole-obINduWAGnqs"
}

# __generated__ by Terraform from "keytouch-cards-staging-photobucket-f0hyegl5dyo3"
resource "aws_s3_bucket_server_side_encryption_configuration" "photo_bucket" {
  lifecycle {
    prevent_destroy = true
  }

  bucket = "keytouch-cards-staging-photobucket-f0hyegl5dyo3"
  region = "us-east-1"
  rule {
    blocked_encryption_types = ["SSE-C"]
    bucket_key_enabled       = false
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# __generated__ by Terraform from "keytouch-cards-staging-sitebucket-crt0pcruekrg"
resource "aws_s3_bucket_server_side_encryption_configuration" "site_bucket" {
  lifecycle {
    prevent_destroy = true
  }

  bucket = "keytouch-cards-staging-sitebucket-crt0pcruekrg"
  region = "us-east-1"
  rule {
    blocked_encryption_types = ["SSE-C"]
    bucket_key_enabled       = false
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# __generated__ by Terraform from "EEHDCK04Q03KS"
resource "aws_cloudfront_origin_access_control" "origin_access" {
  lifecycle {
    prevent_destroy = true
  }

  description                       = ""
  name                              = "keytouch-cards-staging-oac"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# __generated__ by Terraform from "keytouch-cards-staging-sitebucket-crt0pcruekrg"
resource "aws_s3_bucket_policy" "bucket_policy" {
  lifecycle {
    prevent_destroy = true
  }

  bucket = "keytouch-cards-staging-sitebucket-crt0pcruekrg"
  policy = jsonencode({
    Statement = [{
      Action = "s3:GetObject"
      Condition = {
        StringEquals = {
          "AWS:SourceArn" = "arn:aws:cloudfront::856551316572:distribution/E1PWKMVOR1O3KA"
        }
      }
      Effect = "Allow"
      Principal = {
        Service = "cloudfront.amazonaws.com"
      }
      Resource = "arn:aws:s3:::keytouch-cards-staging-sitebucket-crt0pcruekrg/*"
    }]
    Version = "2012-10-17"
  })
  region = "us-east-1"
}

# __generated__ by Terraform from "yawyuee1a0"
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
  name                         = "keytouch-cards-staging-api"
  protocol_type                = "HTTP"
  region                       = "us-east-1"
  route_key                    = null
  route_selection_expression   = "$request.method $request.path"
  tags                         = {}
  tags_all                     = {}
  target                       = null
  version                      = null
  cors_configuration {
    allow_credentials = false
    allow_headers     = ["content-type"]
    allow_methods     = ["OPTIONS", "POST"]
    allow_origins     = ["https://d3c3g0zwksuead.cloudfront.net"]
    expose_headers    = []
    max_age           = 0
  }
}

# __generated__ by Terraform from "keytouch-cards-staging-sitebucket-crt0pcruekrg"
resource "aws_s3_bucket_public_access_block" "site_bucket" {
  lifecycle {
    prevent_destroy = true
  }

  block_public_acls       = true
  block_public_policy     = true
  bucket                  = "keytouch-cards-staging-sitebucket-crt0pcruekrg"
  ignore_public_acls      = true
  region                  = "us-east-1"
  restrict_public_buckets = true
  skip_destroy            = null
}

# __generated__ by Terraform from "keytouch-cards-staging-ApiFunction-UNHtWGHXKdhD/keytouch-cards-staging-ApiPermission-Az9cMFfm38lV"
resource "aws_lambda_permission" "api_permission" {
  lifecycle {
    prevent_destroy = true
  }

  action                   = "lambda:InvokeFunction"
  event_source_token       = null
  function_name            = "keytouch-cards-staging-ApiFunction-UNHtWGHXKdhD"
  function_url_auth_type   = null
  invoked_via_function_url = null
  principal                = "apigateway.amazonaws.com"
  principal_org_id         = null
  qualifier                = null
  region                   = "us-east-1"
  source_account           = null
  source_arn               = "arn:aws:execute-api:us-east-1:856551316572:yawyuee1a0/*/*/*"
  statement_id             = "keytouch-cards-staging-ApiPermission-Az9cMFfm38lV"
}

# __generated__ by Terraform from "keytouch-cards-staging-ApiRole-obINduWAGnqs:application"
resource "aws_iam_role_policy" "api_role_application" {
  lifecycle {
    prevent_destroy = true
  }

  name = "application"
  policy = jsonencode({
    Statement = [{
      Action   = ["dynamodb:GetItem", "dynamodb:Scan", "dynamodb:UpdateItem"]
      Effect   = "Allow"
      Resource = "arn:aws:dynamodb:us-east-1:856551316572:table/keytouch-cards-staging-Inventory-OAN5M7WWE4LY"
      }, {
      Action   = ["bedrock:InvokeModel"]
      Effect   = "Allow"
      Resource = "*"
      }, {
      Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
      Effect   = "Allow"
      Resource = "*"
      }, {
      Action   = ["secretsmanager:GetSecretValue"]
      Effect   = "Allow"
      Resource = "arn:aws:secretsmanager:us-east-1:856551316572:secret:keytouch/stripe/secret-key-pIE4ca"
      }, {
      Action   = ["secretsmanager:GetSecretValue"]
      Effect   = "Allow"
      Resource = "arn:aws:secretsmanager:us-east-1:856551316572:secret:keytouch/stripe/webhook-secret-DEZ9vE"
    }]
    Version = "2012-10-17"
  })
  role = "keytouch-cards-staging-ApiRole-obINduWAGnqs"
}

# __generated__ by Terraform from "yawyuee1a0/io5mpme"
resource "aws_apigatewayv2_route" "api_route" {
  lifecycle {
    prevent_destroy = true
  }

  api_id                              = "yawyuee1a0"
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
  target                              = "integrations/2hc9e9m"
}

# __generated__ by Terraform
resource "aws_lambda_function" "api_function" {
  lifecycle {
    prevent_destroy = true
    # Keep the live code during adoption; AWS does not return its S3 source.
    # Remove these ignores when intentionally deploying a new Lambda release.
    ignore_changes = [s3_bucket, s3_key, s3_object_version]
  }

  architectures                        = ["x86_64"]
  code_signing_config_arn              = null
  description                          = null
  filename                             = null
  function_name                        = "keytouch-cards-staging-ApiFunction-UNHtWGHXKdhD"
  handler                              = "handler.handler"
  image_uri                            = null
  kms_key_arn                          = null
  layers                               = []
  memory_size                          = 256
  package_type                         = "Zip"
  publish                              = null
  publish_to                           = null
  region                               = "us-east-1"
  replace_security_groups_on_destroy   = null
  replacement_security_group_ids       = null
  reserved_concurrent_executions       = -1
  role                                 = "arn:aws:iam::856551316572:role/keytouch-cards-staging-ApiRole-obINduWAGnqs"
  runtime                              = "python3.12"
  s3_bucket                            = "keytouch-cards-artifacts-856551316572-us-east-1"
  s3_key                               = "release/handler.zip"
  s3_object_version                    = null
  skip_destroy                         = false
  source_kms_key_arn                   = null
  tags                                 = {}
  tags_all                             = {}
  timeout                              = 25
  use_resource_timeout_for_propagation = null
  environment {
    variables = {
      BEDROCK_MODEL_ID          = "amazon.nova-lite-v1:0"
      RELEASE_VERSION           = "kt-20261103-220405-67d0548a"
      SITE_ORIGIN               = "https://d3c3g0zwksuead.cloudfront.net"
      STRIPE_SECRET_ARN         = "arn:aws:secretsmanager:us-east-1:856551316572:secret:keytouch/staging/stripe-secret-key-faohAa"
      STRIPE_WEBHOOK_SECRET_ARN = "arn:aws:secretsmanager:us-east-1:856551316572:secret:keytouch/stripe/webhook-secret-DEZ9vE"
      TABLE_NAME                = "keytouch-cards-staging-Inventory-OAN5M7WWE4LY"
    }
  }
  ephemeral_storage {
    size = 512
  }
  logging_config {
    application_log_level = null
    log_format            = "Text"
    log_group             = "/aws/lambda/keytouch-cards-staging-ApiFunction-UNHtWGHXKdhD"
    system_log_level      = null
  }
  tracing_config {
    mode = "PassThrough"
  }
}

# __generated__ by Terraform from "keytouch-cards-staging-ApiRole-obINduWAGnqs"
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
  name                  = "keytouch-cards-staging-ApiRole-obINduWAGnqs"
  path                  = "/"
  permissions_boundary  = null
  tags                  = {}
  tags_all              = {}
}

# __generated__ by Terraform from "E1PWKMVOR1O3KA"
resource "aws_cloudfront_distribution" "distribution" {
  lifecycle {
    prevent_destroy = true
  }

  aliases             = ["keytouch.me", "www.keytouch.me"]
  anycast_ip_list_id  = null
  comment             = null
  default_root_object = "index.html"
  enabled             = true
  http_version        = "http2"
  is_ipv6_enabled     = true
  price_class         = "PriceClass_All"
  retain_on_delete    = false
  staging             = false
  tags                = {}
  tags_all            = {}
  wait_for_deployment = true
  web_acl_id          = null
  default_cache_behavior {
    allowed_methods            = ["GET", "HEAD"]
    cache_policy_id            = null
    cached_methods             = ["GET", "HEAD"]
    compress                   = true
    default_ttl                = 86400
    field_level_encryption_id  = null
    max_ttl                    = 31536000
    min_ttl                    = 0
    origin_request_policy_id   = null
    realtime_log_config_arn    = null
    response_headers_policy_id = null
    smooth_streaming           = false
    target_origin_id           = "site"
    trusted_key_groups         = []
    trusted_signers            = []
    viewer_protocol_policy     = "redirect-to-https"
    forwarded_values {
      headers                 = []
      query_string            = false
      query_string_cache_keys = []
      cookies {
        forward           = "none"
        whitelisted_names = []
      }
    }
    grpc_config {
      enabled = false
    }
  }
  origin {
    connection_attempts         = 3
    connection_timeout          = 10
    domain_name                 = "keytouch-cards-staging-sitebucket-crt0pcruekrg.s3.us-east-1.amazonaws.com"
    origin_access_control_id    = "EEHDCK04Q03KS"
    origin_id                   = "site"
    origin_path                 = null
    response_completion_timeout = 0
  }
  restrictions {
    geo_restriction {
      locations        = []
      restriction_type = "none"
    }
  }
  viewer_certificate {
    acm_certificate_arn            = "arn:aws:acm:us-east-1:856551316572:certificate/20cc9cd3-700b-4f15-bb92-af6190af90a4"
    cloudfront_default_certificate = false
    iam_certificate_id             = null
    minimum_protocol_version       = "TLSv1.2_2021"
    ssl_support_method             = "sni-only"
  }
}

# __generated__ by Terraform from "yawyuee1a0/2hc9e9m"
resource "aws_apigatewayv2_integration" "api_integration" {
  lifecycle {
    prevent_destroy = true
  }

  api_id                        = "yawyuee1a0"
  connection_id                 = null
  connection_type               = "INTERNET"
  content_handling_strategy     = null
  credentials_arn               = null
  description                   = null
  integration_method            = "POST"
  integration_subtype           = null
  integration_type              = "AWS_PROXY"
  integration_uri               = "arn:aws:lambda:us-east-1:856551316572:function:keytouch-cards-staging-ApiFunction-UNHtWGHXKdhD"
  passthrough_behavior          = null
  payload_format_version        = "2.0"
  region                        = "us-east-1"
  request_parameters            = {}
  request_templates             = {}
  template_selection_expression = null
  timeout_milliseconds          = 30000
}

# __generated__ by Terraform from "yawyuee1a0/$default"
resource "aws_apigatewayv2_stage" "api_stage" {
  lifecycle {
    prevent_destroy = true
  }

  api_id                = "yawyuee1a0"
  auto_deploy           = true
  client_certificate_id = null
  description           = null
  name                  = "$default"
  region                = "us-east-1"
  stage_variables       = {}
  tags                  = {}
  tags_all              = {}
  default_route_settings {
    data_trace_enabled       = false
    detailed_metrics_enabled = false
    throttling_burst_limit   = 0
    throttling_rate_limit    = 0
  }
}

# __generated__ by Terraform from "keytouch-cards-staging-Inventory-OAN5M7WWE4LY"
resource "aws_dynamodb_table" "inventory" {
  lifecycle {
    prevent_destroy = true
  }

  billing_mode                = "PAY_PER_REQUEST"
  deletion_protection_enabled = false
  hash_key                    = "id"
  name                        = "keytouch-cards-staging-Inventory-OAN5M7WWE4LY"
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
  tags                        = {}
  tags_all                    = {}
  write_capacity              = 0
  attribute {
    name = "id"
    type = "S"
  }
  point_in_time_recovery {
    enabled                 = true
    recovery_period_in_days = 35
  }
  ttl {
    attribute_name = null
    enabled        = false
  }
}

# __generated__ by Terraform from "keytouch-cards-staging-photobucket-f0hyegl5dyo3"
resource "aws_s3_bucket_versioning" "photo_bucket" {
  lifecycle {
    prevent_destroy = true
  }

  bucket = "keytouch-cards-staging-photobucket-f0hyegl5dyo3"
  mfa    = null
  region = "us-east-1"
  versioning_configuration {
    mfa_delete = "Disabled"
    status     = "Enabled"
  }
}

# __generated__ by Terraform from "keytouch-cards-staging-photobucket-f0hyegl5dyo3"
resource "aws_s3_bucket" "photo_bucket" {
  lifecycle {
    prevent_destroy = true
  }

  bucket              = "keytouch-cards-staging-photobucket-f0hyegl5dyo3"
  bucket_namespace    = "global"
  force_destroy       = false
  object_lock_enabled = false
  region              = "us-east-1"
  tags                = {}
  tags_all            = {}
}

# __generated__ by Terraform from "keytouch-cards-staging-sitebucket-crt0pcruekrg"
resource "aws_s3_bucket" "site_bucket" {
  lifecycle {
    prevent_destroy = true
  }

  bucket              = "keytouch-cards-staging-sitebucket-crt0pcruekrg"
  bucket_namespace    = "global"
  force_destroy       = false
  object_lock_enabled = false
  region              = "us-east-1"
  tags                = {}
  tags_all            = {}
}
