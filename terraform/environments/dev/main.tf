# Low-cost resource that proves the pipeline works end to end.
module "pipeline_validation" {
  source = "../../modules/ssm-parameter"

  name        = "/platform/dev/pipeline-validation"
  description = "Validates the awsrepo Terraform pipeline in dev."
  value       = "ok"
}
