#!/usr/bin/env bash
# Plans the dev CI roles in terraform/bootstrap. It never applies changes.
# Requires EXPECTED_AWS_ACCOUNT_ID, TF_STATE_BUCKET, and
# terraform/bootstrap/terraform.tfvars.
set -euo pipefail
# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

need aws terraform jq
check_account
dir="$REPO_ROOT/terraform/bootstrap"
[[ -f "$dir/terraform.tfvars" ]] || die "Copy terraform.tfvars.example to terraform.tfvars in terraform/bootstrap and review it."

# Confirm the existing bucket is protected before storing state in it.
[[ -n "${TF_STATE_BUCKET:-}" ]] || die "Set TF_STATE_BUCKET."
owner=(--bucket "$TF_STATE_BUCKET" --expected-bucket-owner "$EXPECTED_AWS_ACCOUNT_ID")
[[ "$(aws s3api get-bucket-versioning "${owner[@]}" --query Status --output text)" == "Enabled" ]] \
  || die "Versioning is not enabled on the state bucket."
[[ "$(aws s3api get-public-access-block "${owner[@]}" --output json \
  | jq '[.PublicAccessBlockConfiguration[]] | length == 4 and all')" == "true" ]] \
  || die "Public access is not fully blocked on the state bucket."

tf_init "$dir" "awsrepo/bootstrap/terraform.tfstate"
terraform -chdir="$dir" plan -input=false -out=bootstrap.tfplan
echo
echo "Nothing was applied. Review this plan and get approval for the IAM changes before applying it."
