#!/usr/bin/env bash
# Scans for misconfigurations and committed secrets. Needs no AWS access.
set -euo pipefail
# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

need trivy checkov
cd "$REPO_ROOT"
status=0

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
