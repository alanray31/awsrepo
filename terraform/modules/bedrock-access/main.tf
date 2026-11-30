# Allows calls to the listed models only. Bedrock usage is billed per token.
data "aws_iam_policy_document" "invoke" {
  statement {
    sid       = "InvokeApprovedModels"
    actions   = ["bedrock:InvokeModel", "bedrock:InvokeModelWithResponseStream"]
    resources = var.model_arns
  }
}

resource "aws_iam_policy" "this" {
  name        = var.name
  description = "Invoke approved Amazon Bedrock models"
  policy      = data.aws_iam_policy_document.invoke.json
}
