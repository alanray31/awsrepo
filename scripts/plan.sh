#!/usr/bin/env bash
# Usage: scripts/plan.sh dev
# Saves a plan and prints its actions, addresses, and fingerprint, but no values.
set -euo pipefail
# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

require_dev "${1:-}"
need aws terraform jq
check_account
export TF_VAR_aws_account_id="$EXPECTED_AWS_ACCOUNT_ID" TF_VAR_aws_region="$AWS_REGION"

dir="$REPO_ROOT/terraform/environments/dev"
tf_init "$dir" "awsrepo/dev/platform.tfstate"
umask 077
terraform -chdir="$dir" plan -input=false -lock-timeout=2m -out=dev.tfplan >/dev/null

summary="$(plan_summary "$dir" dev.tfplan)"
fingerprint="$(plan_fingerprint "$dir" dev.tfplan)"
echo "$summary"
echo "Plan fingerprint: $fingerprint"

if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
  {
    echo "### Terraform plan: dev"
    echo '```text'
    echo "$summary"
    echo '```'
    echo "Commit: \`${GITHUB_SHA:-unknown}\`"
    echo
    echo "Plan fingerprint: \`$fingerprint\`"
  } >>"$GITHUB_STEP_SUMMARY"
fi
