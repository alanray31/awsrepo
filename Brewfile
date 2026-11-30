# DevOps workstation packages.
# Install without upgrading existing packages:
#   brew trust --formula hashicorp/tap/terraform
#   brew bundle install --no-upgrade --file=Brewfile
#
# Not listed here:
#   - TFLint: installed from a verified GitHub release by scripts/install-tools.sh
#   - Checkov: the Homebrew 3.4.11 package lacks the CKV2 graph checks, so
#     scripts/install-tools.sh installs it with uv
#   - Docker: requires separate approval
#   - Terragrunt: not needed for the per-environment root module layout

tap "hashicorp/tap"

# Infrastructure
brew "hashicorp/tap/terraform"
brew "awscli"
brew "terraform-docs"

# Source control and CI
brew "git"
brew "gh"
brew "actionlint"
brew "pre-commit"

# Languages
brew "python@3.14"
brew "uv"
brew "node" # includes npm

# Utilities
brew "jq"
brew "yq"
brew "wget"
brew "tree"

# Linting and security
brew "shellcheck"
brew "trivy"

# Applications
cask "visual-studio-code"
cask "session-manager-plugin" # pkg installer: prompts for an administrator password
