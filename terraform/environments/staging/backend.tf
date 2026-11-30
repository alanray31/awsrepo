# Remaining settings come from backend.hcl locally, or -backend-config in CI.
terraform {
  backend "s3" {}
}
