#!/usr/bin/env bash
# Usage: scripts/health-check.sh dev
# Checks the deployed validation parameter directly through the AWS API.
set -euo pipefail
# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

require_dev "${1:-}"
need aws jq
check_account

name="/platform/dev/pipeline-validation"
result="$(aws ssm get-parameter --with-decryption --name "$name" --region "$AWS_REGION" --output json)" \
  || die "Could not read $name."
jq -e '.Parameter.Type == "SecureString" and .Parameter.Value == "ok"' <<<"$result" >/dev/null \
  || die "$name exists but does not have the expected type and value."
echo "Healthy: $name (version $(jq -r '.Parameter.Version' <<<"$result"))"
