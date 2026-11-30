# Deployment report

Started: 2026-11-29. Updated: 2026-11-30. Branch: `feature/terraform-pipeline`. AWS account: `856551316572` (confirmed by the owner).

**Nothing has been deployed.** No AWS resources, IAM settings, or Terraform state were changed, and no
GitHub repository settings or variables were changed. The feature branch is in
[pull request #1](https://github.com/alanray31/awsrepo/pull/1), which has not been merged.

## Phase status

| Phase | Status | Result |
|---|---|---|
| 1. Discovery | PASS | Checked macOS 27.2.1, Apple M3 Max, tools, shell files, GitHub, and AWS. Backed up the shell files. |
| 2. Tools | PASS | All required tools are installed. Docker, Terragrunt, and Copilot were left out. |
| 3. VS Code | PASS | Installed all 10 requested extensions and added workspace settings. |
| 4. GitHub | PASS | Signed in as `alanray31`, cloned the repository, pushed the feature branch, and opened pull request #1. Nothing has been merged. |
| 5. AWS | BLOCKED | The account and inventory were checked through the AWS connector. Local sign-in, dev roles, and GitHub OIDC sign-in are not set up. |
| 6. Terraform structure | PASS | Added the configurations, provider lock files, and scripts. All 4 root configurations validate. |
| 7. Remote state | BLOCKED | The existing bucket's settings were checked, but the backend has not been used. Extra deletion protection needs approval. |
| 8. GitHub Actions | BLOCKED | The checks workflow runs on pull request #1; see it for current results. The plan and apply workflows have not run. Repository variables are not set. Required reviewers cannot be enforced, so there is no production workflow. |
| 9. Modules | PASS | All 17 service modules and the SSM module validate and pass security scans. None of the service modules are used or deployed. |
| 10. Testing | BLOCKED | All checks that do not need AWS pass. The Terraform plan and deployment check have not run. |
| 11. Documentation | PASS | Added the architecture guide, operations guide, and this report. |

## Tool versions

| Tool | Version | Tool | Version |
|---|---|---|---|
| Homebrew | 7.0.17 | jq | 1.8.2 |
| Terraform | 1.17.2 | yq | 4.54.3 |
| AWS CLI | 2.42.6 | wget | 1.25.0 |
| Session Manager plugin | 1.2.896.0 | tree | 2.3.2 |
| Git | 2.56.1 | TFLint | 0.66.0 |
| GitHub CLI | 2.106.0 | Trivy | 0.76.2 |
| VS Code | 1.148.0 | Checkov | 3.4.11 |
| Python (`python3`) | 3.15.2 | pre-commit | 4.7.0 |
| Python (`python3.14`) | 3.14.10 | ShellCheck | 0.11.0 (Homebrew package) |
| uv | 0.13.10 | actionlint | 1.7.12 |
| Node.js | 26.13.1 | terraform-docs | 0.25.1 |
| npm | 11.20.0 | AWS provider | 6.74.0 |

Homebrew could not find a TFLint formula, so TFLint was installed from its official release after its
checksum and GitHub attestation were verified. Its Homebrew cask was not used because it removes the
macOS quarantine flag. Only HashiCorp's `terraform` formula was trusted, not its whole tap.

## Checks

| Check | Result |
|---|---|
| Homebrew doctor and Brewfile | PASS |
| GitHub sign-in | PASS: `alanray31`, repository administrator |
| AWS STS | PASS through the AWS connector (IAM user `alanray`); BLOCKED for the local AWS CLI |
| Terraform format | PASS |
| Terraform init (without the backend) and validate | PASS: 22 of 22 (4 root configurations and 18 modules) |
| Terraform init (with the S3 backend) | BLOCKED: needs local AWS sign-in |
| TFLint, ShellCheck, and actionlint | PASS |
| Deployment safeguard tests | PASS: 11 of 11, using fake AWS and Terraform commands |
| Trivy secret scan (whole repository) | PASS |
| Trivy misconfiguration scan (`terraform/`, medium severity and above) | PASS |
| Checkov (`terraform/`) | PASS: 178 passed, 0 failed, 0 skipped, with 72 CKV2_AWS graph checks available |
| Checkov (GitHub Actions) | PASS: 96 passed, 0 failed, 0 skipped |
| pre-commit configuration | PASS; the Git hook is not installed |
| `install-ci-tools.sh` on a GitHub runner | PASS |
| Terraform plan | BLOCKED: needs AWS access; no plan exists |
| Terraform apply and health check | BLOCKED: need approval and the steps below |

**Correction:** The first local Checkov results were incomplete. Homebrew's Checkov 3.4.11 package
includes none of the graph check definition files, so it skipped the CKV2 checks without warning. The
first GitHub run used the PyPI package and found 4 problems that the local scan had missed. Checkov is
now installed with uv, and `security-scan.sh` stops if too few graph checks are available.

All findings were fixed, not suppressed:

- **Local scans:** CloudFront now has a backup origin. The apply workflow reads its approval from a
  repository variable instead of typed inputs.
- **First GitHub run:** The SSM parameter is encrypted. The S3 module sends EventBridge notifications
  and requires replication. The CloudFront module creates a logged web ACL with the Log4j rules. It
  also includes the anonymous IP rules in count-only mode, so those matches are not blocked.

 Checkov and Trivy
misconfiguration scans did not cover `infra/terraform/`. The Trivy secret scan did.

## Existing setup

- The state bucket has versioning, SSE-S3 encryption, full public access blocking, and a TLS-only
  policy. It had no current objects. Older object versions were not checked. Its bucket policy does
  not protect it from accidental deletion.
- Both `awsrepo-terraform-*` staging roles expect GitHub's older subject format. This repository uses
  the immutable format, so it cannot currently assume them. AWS shows no recorded use of either role.
- There are two GitHub OIDC providers. The one whose URL ends in `/` looks like a mistake.
- IAM Identity Center is active. Its users and permission sets were not checked.
- `infra/terraform/` manages live Keytouch resources using state stored on the original workstation.
  It was not changed, and no Terraform commands or scripts were run there.

## Approvals and next steps

1. Review pull request #1 and its checks.
2. Set up local AWS sign-in with IAM Identity Center. This may need a user and permission set.
3. Review the bootstrap plan, then approve creating the two dev roles.
4. Approve setting the GitHub repository variables.
5. Approve merging to `main`. The dev workflows can only run from `main`.
6. Run and review the dev plan, then approve applying it. It should create one SSM parameter.
7. Decide separately on state bucket deletion protection, the older staging roles, the extra OIDC
   provider, and how to enforce production approval.

See the [operations guide](operations.md) for deployment, rollback, and state recovery.
