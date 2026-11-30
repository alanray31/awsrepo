#!/usr/bin/env bash
# Scans for misconfigurations and committed secrets. Needs no AWS access.
set -euo pipefail
# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

need trivy checkov
cd "$REPO_ROOT"
status=0

# An incomplete Checkov package can skip its graph checks and still pass.
graph_checks="$(checkov --list --framework terraform 2>/dev/null \
  | grep -oE 'CKV2_AWS_[0-9]+' | sort -u | wc -l | tr -d ' ')" || graph_checks=0
[[ "$graph_checks" -ge 50 ]] \
  || die "Checkov has only $graph_checks CKV2_AWS graph checks, so the scan would be incomplete. Run scripts/install-tools.sh and make sure ~/.local/bin comes first on PATH."
echo "Checkov graph checks available: $graph_checks"

echo "== trivy: secrets (whole repository)"
trivy fs --quiet --scanners secret --exit-code 1 --skip-dirs '**/.terraform' . || status=1

echo "== trivy: misconfigurations (terraform/)"
trivy config --quiet --severity MEDIUM,HIGH,CRITICAL --exit-code 1 \
  --skip-dirs '**/.terraform' terraform || status=1

echo "== checkov: terraform/"
checkov --directory terraform --framework terraform --quiet --compact \
  --skip-path '\.terraform/' || status=1

if [[ -d .github/workflows ]]; then
  echo "== checkov: GitHub Actions"
  checkov --directory . --framework github_actions --quiet --compact || status=1
fi

[[ $status -eq 0 ]] || die "Security scan found problems."
echo "All security checks passed."
