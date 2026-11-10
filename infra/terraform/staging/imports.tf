import {
  to = aws_apigatewayv2_api.api
  id = "yawyuee1a0"
}

import {
  to = aws_lambda_function.api_function
  id = "keytouch-cards-staging-ApiFunction-UNHtWGHXKdhD"
}

import {
  to = aws_apigatewayv2_integration.api_integration
  id = "yawyuee1a0/2hc9e9m"
}

import {
  to = aws_lambda_permission.api_permission
  id = "keytouch-cards-staging-ApiFunction-UNHtWGHXKdhD/keytouch-cards-staging-ApiPermission-Az9cMFfm38lV"
}

import {
  to = aws_iam_role.api_role
  id = "keytouch-cards-staging-ApiRole-obINduWAGnqs"
}

import {
  to = aws_iam_role_policy.api_role_application
  id = "keytouch-cards-staging-ApiRole-obINduWAGnqs:application"
}

import {
  to = aws_iam_role_policy.api_role_read-staging-stripe-key
  id = "keytouch-cards-staging-ApiRole-obINduWAGnqs:read-staging-stripe-key"
}

import {
  to = aws_apigatewayv2_route.api_route
  id = "yawyuee1a0/io5mpme"
}

import {
  to = aws_apigatewayv2_stage.api_stage
  id = "yawyuee1a0/$default"
}

import {
  to = aws_s3_bucket_policy.bucket_policy
  id = "keytouch-cards-staging-sitebucket-crt0pcruekrg"
}

import {
  to = aws_cloudfront_distribution.distribution
  id = "E1PWKMVOR1O3KA"
}

import {
  to = aws_dynamodb_table.inventory
  id = "keytouch-cards-staging-Inventory-OAN5M7WWE4LY"
}

import {
  to = aws_cloudfront_origin_access_control.origin_access
  id = "EEHDCK04Q03KS"
}

import {
  to = aws_s3_bucket.photo_bucket
  id = "keytouch-cards-staging-photobucket-f0hyegl5dyo3"
}

import {
  to = aws_s3_bucket_public_access_block.photo_bucket
  id = "keytouch-cards-staging-photobucket-f0hyegl5dyo3"
}

import {
  to = aws_s3_bucket_server_side_encryption_configuration.photo_bucket
  id = "keytouch-cards-staging-photobucket-f0hyegl5dyo3"
}

import {
  to = aws_s3_bucket_versioning.photo_bucket
  id = "keytouch-cards-staging-photobucket-f0hyegl5dyo3"
}

import {
  to = aws_s3_bucket.site_bucket
  id = "keytouch-cards-staging-sitebucket-crt0pcruekrg"
}

import {
  to = aws_s3_bucket_public_access_block.site_bucket
  id = "keytouch-cards-staging-sitebucket-crt0pcruekrg"
}

import {
  to = aws_s3_bucket_server_side_encryption_configuration.site_bucket
  id = "keytouch-cards-staging-sitebucket-crt0pcruekrg"
}
