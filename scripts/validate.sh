#!/usr/bin/env bash
# Checks formatting, configuration, scripts, and workflows. Needs no AWS access.
set -euo pipefail
# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

need terraform tflint shellcheck actionlint
cd "$REPO_ROOT"

echo "== terraform fmt"
terraform fmt -check -recursive -diff terraform

# Keep TF_DATA_DIR separate so validation never changes a configured backend.
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
export TF_PLUGIN_CACHE_DIR="$work/plugins"
mkdir -p "$TF_PLUGIN_CACHE_DIR"

for dir in terraform/bootstrap terraform/environments/*/; do
  dir="${dir%/}"
  echo "== terraform validate: $dir"
  export TF_DATA_DIR="$work/data/${dir//\//_}"
  terraform -chdir="$dir" init -backend=false -input=false -lockfile=readonly >/dev/null
  terraform -chdir="$dir" validate
done
unset TF_DATA_DIR

# Modules are checked in a copy, so no lock files are written to the repository.
cp -R terraform/modules "$work/modules"
for dir in "$work"/modules/*/; do
  echo "== terraform validate: modules/$(basename "$dir")"
  terraform -chdir="$dir" init -backend=false -input=false >/dev/null
  terraform -chdir="$dir" validate
  if compgen -G "${dir}tests/*.tftest.hcl" >/dev/null; then
    terraform -chdir="$dir" test
  fi
done

echo "== tflint"
tflint --init --config="$REPO_ROOT/.tflint.hcl" >/dev/null
tflint --chdir=terraform --recursive --config="$REPO_ROOT/.tflint.hcl"

echo "== shellcheck"
shellcheck -x scripts/*.sh

if compgen -G ".github/workflows/*.yml" >/dev/null; then
  echo "== actionlint"
  actionlint
fi

echo "All validation checks passed."
