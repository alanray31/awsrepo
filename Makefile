.PHONY: help install configure validate test security check plan-dev health-dev

help: ## Show available commands
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "%-12s %s\n", $$1, $$2}'

install: ## Install workstation tools
	scripts/install-tools.sh

configure: ## Set up VS Code extensions and check the workstation
	scripts/configure-workstation.sh

validate: ## Check formatting, configuration, scripts, and workflows
	scripts/validate.sh

test: ## Test the deployment safeguards without using AWS
	tests/test-safeguards.sh

security: ## Scan for secrets and misconfigurations
	scripts/security-scan.sh

check: validate test security ## Run all checks that do not need AWS

plan-dev: ## Plan dev (needs AWS sign-in)
	scripts/plan.sh dev

health-dev: ## Check the deployed dev resource (needs AWS sign-in)
	scripts/health-check.sh dev
