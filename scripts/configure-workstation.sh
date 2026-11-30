#!/usr/bin/env bash
# Installs the recommended VS Code extensions and checks shell and Git setup.
# It does not edit shell configuration files.
set -euo pipefail
# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

need jq code git gh

installed="$(code --list-extensions | tr '[:upper:]' '[:lower:]')"
while IFS= read -r extension; do
  if grep -qx "$extension" <<<"$installed"; then
    echo "Already installed: $extension"
  else
    code --install-extension "$extension"
  fi
done < <(jq -r '.recommendations[] | ascii_downcase' "$REPO_ROOT/.vscode/extensions.json")

brew_bin=/opt/homebrew/bin
[[ "$(uname -m)" == "x86_64" ]] && brew_bin=/usr/local/bin
for dir in "$brew_bin" "$HOME/.local/bin"; do
  [[ ":$PATH:" == *":$dir:"* ]] || echo "WARNING: $dir is not on PATH."
done

git config --get user.name >/dev/null || echo "WARNING: git user.name is not set."
git config --get user.email >/dev/null || echo "WARNING: git user.email is not set."
gh auth status >/dev/null 2>&1 || echo "WARNING: GitHub CLI is not signed in; run 'gh auth login'."
