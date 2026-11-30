# Uses a mock provider, so these tests never contact AWS.
mock_provider "aws" {}

variables {
  description = "Test"
  value       = "ok"
}

run "accepts_the_dev_name" {
  command = plan

  variables {
    name = "/platform/dev/pipeline-validation"
  }
}

run "rejects_the_awsrepo_prefix" {
  command = plan

  variables {
    name = "/awsrepo/dev/pipeline-validation"
  }

  expect_failures = [var.name]
}

run "rejects_mixed_case_aws" {
  command = plan

  variables {
    name = "/AwsExample/value"
  }

  expect_failures = [var.name]
}

run "rejects_ssm" {
  command = plan

  variables {
    name = "/ssm-example/value"
  }

  expect_failures = [var.name]
}
