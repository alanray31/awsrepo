#!/usr/bin/env bash
# Usage: scripts/deploy.sh dev PLAN_FINGERPRINT
# Plans again and applies only if the new plan matches the reviewed fingerprint
# and contains no deletes or replacements.
set -euo pipefail
# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

require_dev "${1:-}"
expected="${2:-}"
[[ "$expected" =~ ^[0-9a-f]{64}$ ]] || die "Provide the 64-character fingerprint from the reviewed plan."

need jq terraform
"$REPO_ROOT/scripts/plan.sh" dev
dir="$REPO_ROOT/terraform/environments/dev"
trap 'rm -f "$dir/dev.tfplan"' EXIT

actual="$(plan_fingerprint "$dir" dev.tfplan)"
[[ "$actual" == "$expected" ]] || die "The plan has changed since it was reviewed. Review the new plan first."

# "forget" is refused too, because it would stop managing a live resource.
unsafe="$(terraform -chdir="$dir" show -json dev.tfplan \
  | jq '[.resource_changes[]? | select(.change.actions | any(. == "delete" or . == "forget"))] | length')"
[[ "$unsafe" == "0" ]] || die "The plan would delete, replace, or forget $unsafe resource(s). Refusing to apply."

# A saved plan applies exactly as planned and fails if the state has changed.
terraform -chdir="$dir" apply -input=false -lock-timeout=2m dev.tfplan >/dev/null
echo "Apply finished."
