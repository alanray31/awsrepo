#!/usr/bin/env bash
# Installs workstation tools without upgrading existing packages.
set -euo pipefail
# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

TFLINT_VERSION="0.66.0"
CHECKOV_VERSION="3.4.11" # keep in sync with tests/requirements-ci.txt

[[ "$(uname -s)" == "Darwin" ]] || die "This script supports macOS only."
xcode-select -p >/dev/null 2>&1 || die "Install Xcode Command Line Tools first: xcode-select --install"
need brew

# Trust only this formula from the official HashiCorp tap.
brew tap hashicorp/tap
brew trust --formula hashicorp/tap/terraform
# The Session Manager plugin prompts for an administrator password if missing.
HOMEBREW_NO_AUTO_UPDATE=1 brew bundle install --no-upgrade --file="$REPO_ROOT/Brewfile"

# uv installs the PyPI package, which includes the graph checks that the
# Homebrew package is missing. Python 3.12 matches CI.
uv tool install --python 3.12 --no-build "checkov==$CHECKOV_VERSION"

if command -v tflint >/dev/null 2>&1; then
  echo "TFLint is already installed: $(tflint --version | head -1)"
else
  need gh
  gh auth status >/dev/null 2>&1 || die "Run 'gh auth login' first; it is needed to verify TFLint."
  case "$(uname -m)" in
    arm64) arch=arm64 ;;
    x86_64) arch=amd64 ;;
    *) die "Unsupported architecture: $(uname -m)" ;;
  esac
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  archive="tflint_darwin_${arch}.zip"
  gh release download "v$TFLINT_VERSION" -R terraform-linters/tflint \
    -p "$archive" -p checksums.txt -D "$tmp"
  gh attestation verify "$tmp/checksums.txt" -R terraform-linters/tflint
  (cd "$tmp" && grep " ${archive}\$" checksums.txt | shasum -a 256 -c -)
  unzip -q "$tmp/$archive" tflint -d "$tmp/out"
  mkdir -p "$HOME/.local/bin"
  install -m 0755 "$tmp/out/tflint" "$HOME/.local/bin/tflint"
  echo "Installed TFLint to $HOME/.local/bin. Make sure that directory is on PATH."
fi
