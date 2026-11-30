#!/usr/bin/env bash
# Shared helpers. Source this file; do not run it.
# shellcheck disable=SC2034  # variables are used by the scripts that source this

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AWS_REGION="${AWS_REGION:-us-east-1}"
export AWS_REGION AWS_PAGER=""

die() {
  echo "ERROR: $*" >&2
  exit 1
}

need() {
  local tool
  for tool in "$@"; do
    command -v "$tool" >/dev/null 2>&1 || die "$tool is required. Run scripts/install-tools.sh."
  done
}

# Fails unless the current credentials belong to EXPECTED_AWS_ACCOUNT_ID.
check_account() {
  local actual
  [[ "${EXPECTED_AWS_ACCOUNT_ID:-}" =~ ^[0-9]{12}$ ]] \
    || die "Set EXPECTED_AWS_ACCOUNT_ID to the 12-digit target account."
  actual="$(aws sts get-caller-identity --query Account --output text)" \
    || die "AWS authentication failed. Sign in and try again."
  [[ "$actual" == "$EXPECTED_AWS_ACCOUNT_ID" ]] \
    || die "Signed in to account $actual, but expected $EXPECTED_AWS_ACCOUNT_ID."
}

# Only dev can be planned or deployed. Other environments need a reviewed change.
require_dev() {
  [[ "${1:-}" == "dev" ]] || die "Only 'dev' is supported. Staging and prod are disabled."
}

# Initializes a root module against the remote state bucket.
tf_init() {
  local dir="$1" key="$2"
  [[ -n "${TF_STATE_BUCKET:-}" ]] || die "Set TF_STATE_BUCKET."
  terraform -chdir="$dir" init -input=false -reconfigure -lockfile=readonly \
    -backend-config="bucket=$TF_STATE_BUCKET" \
    -backend-config="key=$key" \
    -backend-config="region=$AWS_REGION" \
    -backend-config="encrypt=true" \
    -backend-config="use_lockfile=true" >/dev/null
}

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum | cut -d' ' -f1
  else
    shasum -a 256 | cut -d' ' -f1
  fi
}

# Hashes what a saved plan would change. Values are hashed, never printed.
plan_fingerprint() {
  local dir="$1" plan="$2"
  terraform -chdir="$dir" show -json "$plan" \
    | jq -cS '{
        resources: [.resource_changes[]? | select(.change.actions != ["no-op"] and .change.actions != ["read"])
          | {address, previous_address, actions: .change.actions, importing: .change.importing,
             before: .change.before, after: .change.after, after_unknown: .change.after_unknown}]
          | sort_by(.address),
        outputs: .output_changes
      }' | sha256
}

# Lists actions and addresses only, with no attribute values.
plan_summary() {
  local dir="$1" plan="$2"
  terraform -chdir="$dir" show -json "$plan" \
    | jq -r '[.resource_changes[]? | select(.change.actions != ["no-op"] and .change.actions != ["read"])]
        | if length == 0 then "No resource changes."
          else .[] | "\(.change.actions | join("+")): \(.address)" end'
}
