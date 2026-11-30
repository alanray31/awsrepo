# Creates only the dev CI roles. The existing OIDC provider, state bucket, and
# awsrepo-terraform-plan/apply (staging) roles are not managed here.

data "aws_iam_openid_connect_provider" "github" {
  arn = "arn:aws:iam::${var.aws_account_id}:oidc-provider/token.actions.githubusercontent.com"
}

data "aws_s3_bucket" "state" {
  bucket = var.state_bucket_name
}

locals {
  state_key     = "awsrepo/dev/platform.tfstate"
  lock_key      = "${local.state_key}.tflock"
  parameter_arn = "arn:aws:ssm:${var.aws_region}:${var.aws_account_id}:parameter/platform/dev/*"

  roles = {
    plan = {
      workflow      = "terraform-plan-dev.yml"
      state_actions = ["s3:GetObject"]
      ssm_actions   = ["ssm:GetParameter", "ssm:GetParameters", "ssm:ListTagsForResource"]
    }
    apply = {
      workflow      = "terraform-apply-dev.yml"
      state_actions = ["s3:GetObject", "s3:PutObject"]
      # No ssm:DeleteParameter: CI must not be able to destroy resources.
      ssm_actions = [
        "ssm:GetParameter",
        "ssm:GetParameters",
        "ssm:ListTagsForResource",
        "ssm:PutParameter",
        "ssm:AddTagsToResource",
        "ssm:RemoveTagsFromResource",
      ]
    }
  }
}

data "aws_iam_policy_document" "trust" {
  for_each = local.roles

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    # This exact repository (by immutable ID), main branch only. Pull request
    # runs have a different subject and cannot assume either role.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["${var.github_subject_prefix}:ref:refs/heads/main"]
    }

    # Only this role's own workflow file, as it exists on main.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:job_workflow_ref"
      values   = ["${var.github_repository}/.github/workflows/${each.value.workflow}@refs/heads/main"]
    }
  }
}

data "aws_iam_policy_document" "permissions" {
  for_each = local.roles

  statement {
    sid       = "ListDevState"
    actions   = ["s3:ListBucket"]
    resources = [data.aws_s3_bucket.state.arn]

    condition {
      test     = "StringEquals"
      variable = "s3:prefix"
      values   = [local.state_key, local.lock_key]
    }
  }

  statement {
    sid       = "DevState"
    actions   = each.value.state_actions
    resources = ["${data.aws_s3_bucket.state.arn}/${local.state_key}"]
  }

  statement {
    sid       = "DevStateLock"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${data.aws_s3_bucket.state.arn}/${local.lock_key}"]
  }

  statement {
    sid       = "DevParameters"
    actions   = each.value.ssm_actions
    resources = [local.parameter_arn]
  }

  # DescribeParameters returns metadata, not values. The AWS provider needs it
  # to refresh parameters, and it is granted across this account and region.
  statement {
    sid       = "DescribeParameters"
    actions   = ["ssm:DescribeParameters"]
    resources = ["arn:aws:ssm:${var.aws_region}:${var.aws_account_id}:*"]
  }
}

resource "aws_iam_role" "ci" {
  for_each = local.roles

  name                 = "awsrepo-dev-terraform-${each.key}"
  description          = "GitHub Actions Terraform ${each.key} role for awsrepo dev"
  assume_role_policy   = data.aws_iam_policy_document.trust[each.key].json
  max_session_duration = 3600

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_iam_role_policy" "ci" {
  for_each = local.roles

  name   = "TerraformDev"
  role   = aws_iam_role.ci[each.key].id
  policy = data.aws_iam_policy_document.permissions[each.key].json
}
