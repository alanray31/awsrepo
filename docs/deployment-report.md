# Deployment report

Started: 2026-11-29. Updated: 2026-11-30. Branch: `feature/terraform-pipeline`. AWS account: `856551316572` (confirmed by the owner).

**The dev CI roles have been created, but the first dev apply failed. No dev parameter exists.** After
approval, the bootstrap apply added 2 IAM roles and 2 inline policies, and six GitHub repository
variables were set. [Pull request #1](https://github.com/alanray31/awsrepo/pull/1) was merged as `50b2b49`.

### First dev apply

OIDC sign-in, the approved commit, and the plan fingerprint all passed. SSM then rejected
`/awsrepo/dev/pipeline-validation`, because it reserves names that start with `aws` or `ssm`, in any
letter case. Validation, the security scans, and the plan did not catch this.

- No parameter was created, and no state lock remained.
- Terraform saved a dev state file with no resources and one output containing the rejected name. It
  can stay in place.
- The fix uses `/platform/dev/`. The `ssm-parameter` module now rejects reserved names before planning,
  and `scripts/validate.sh` runs tests for this rule.
- Both dev roles allow access only to the old path, so their policies must be updated before another
  apply.

## Phase status

| Phase | Status | Result |
|---|---|---|
| 1. Discovery | PASS | Checked macOS 27.2.1, Apple M3 Max, tools, shell files, GitHub, and AWS. Backed up the shell files. |
| 2. Tools | PASS | All required tools are installed. Docker, Terragrunt, and Copilot were left out. |
| 3. VS Code | PASS | Installed all 10 requested extensions and added workspace settings. |
| 4. GitHub | PASS | Signed in as `alanray31`, cloned the repository, pushed the feature branch, and opened pull request #1. Nothing has been merged. |
| 5. AWS | PASS | Local sign-in uses temporary credentials. GitHub OIDC sign-in works with both dev roles. The roles still need the parameter path fix described below. |
| 6. Terraform structure | PASS | Added the configurations, provider lock files, and scripts. All 4 root configurations validate. |
| 7. Remote state | BLOCKED | Bootstrap and dev state are stored in the existing bucket. Dev state contains no resources because the first apply failed. Extra deletion protection needs approval. |
| 8. GitHub Actions | BLOCKED | The checks and plan workflows pass. The first apply workflow run failed. Required reviewers cannot be enforced, so there is no production workflow. |
| 9. Modules | PASS | All 17 service modules and the SSM module validate and pass security scans. None of the service modules are used or deployed. |
| 10. Testing | FAIL | The first dev apply failed because SSM reserves the parameter name. No parameter was created. The fix needs approval. |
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
| AWS STS | PASS through the AWS connector and the local AWS CLI (IAM user `alanray`; temporary credentials confirmed locally) |
| Terraform format | PASS |
| Terraform init (without the backend) and validate | PASS: 22 of 22 (4 root configurations and 18 modules) |
| Terraform init (with the S3 backend) | PASS for bootstrap; NOT RUN for dev |
| TFLint, ShellCheck, and actionlint | PASS |
| Deployment safeguard tests | PASS: 11 of 11, using fake AWS and Terraform commands |
| Trivy secret scan (whole repository) | PASS |
| Trivy misconfiguration scan (`terraform/`, medium severity and above) | PASS |
| Checkov (`terraform/`) | PASS: 178 passed, 0 failed, 0 skipped, with 72 CKV2_AWS graph checks available |
| Checkov (GitHub Actions) | PASS: 96 passed, 0 failed, 0 skipped |
| pre-commit configuration | PASS; the Git hook is not installed |
| `install-ci-tools.sh` on a GitHub runner | PASS |
| Bootstrap plan | PASS: 4 to add, 0 to change, 0 to destroy (commit `42c331f`) |
| Bootstrap apply | PASS: 4 added, 0 changed, 0 destroyed, using the approved saved plan |
| Live role trust and permissions | PASS: both roles match the approved plan, with no managed policies attached |
| Bootstrap follow-up plan | PASS: no changes |
| Existing staging roles, OIDC providers, and bucket settings | PASS: role trust and permissions and the checked bucket settings are unchanged; both providers are still present |
| First dev plan | PASS: 1 to create, commit `50b2b49`, [run 46396105672](https://github.com/alanray31/awsrepo/actions/runs/46396105672) |
| First dev apply | FAIL: reserved parameter name, [run 46397859543](https://github.com/alanray31/awsrepo/actions/runs/46397859543); not retried; `DEV_APPROVED_PLAN` was deleted |
| Dev health check | NOT RUN: skipped after the apply failed |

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

## Setup found before the bootstrap apply

- The state bucket has versioning, SSE-S3 encryption, full public access blocking, and a TLS-only
  policy. It had no current objects. Older object versions were not checked. Its bucket policy does
  not protect it from accidental deletion.
- Both `awsrepo-terraform-*` staging roles expect GitHub's older subject format. This repository uses
  the immutable format, so it cannot currently assume them. AWS shows no recorded use of either role.
- There are two GitHub OIDC providers. The one whose URL ends in `/` looks like a mistake.
- IAM Identity Center is active, but has no users, groups, or permission sets. Local access uses
  `aws login` instead.
- **Security risk:** The `alanray` IAM user has administrator access, but no MFA as of 2026-11-30. It
  also has an active access key with no recorded use. Add MFA. Check for anything that depends on the
  key before turning it off.
- `infra/terraform/` manages live Keytouch resources using state stored on the original workstation.
  It was not changed, and no Terraform commands or scripts were run there.

## Approvals and next steps

Completed after approval: opening and merging pull request #1, creating the dev roles, setting the
repository variables, running the dev plan, and trying the dev apply once. The apply failed.

1. Add MFA to `alanray`.
2. Open a pull request for the parameter name fix, then approve merging it.
3. Review and approve a bootstrap plan that changes the parameter path in both role policies.
4. Run and review a new dev plan. The earlier fingerprint can no longer be used.
5. Approve a new dev apply, then check the parameter in AWS.
6. Decide separately on state bucket deletion protection, the unused access key, the older staging
   roles, the extra OIDC provider, setting up Identity Center, and how to enforce production approval.

See the [operations guide](operations.md) for deployment, rollback, and state recovery.
