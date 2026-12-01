# Deployment report

Started: 2026-11-29. Updated: 2026-11-30. Deployed commit: `1c6b9bf`. AWS account: `856551316572` (confirmed by the owner).

**The dev pipeline works from start to finish.** It created one SSM parameter,
`/platform/dev/pipeline-validation`. The health check passed, and a follow-up plan shows no changes.
The first apply failed because of a reserved parameter name. The second apply succeeded after the fix
was reviewed and approved.

### First dev apply

OIDC sign-in, the approved commit, and the plan fingerprint all passed. SSM then rejected
`/awsrepo/dev/pipeline-validation`, because it reserves names that start with `aws` or `ssm`, in any
letter case. Validation, the security scans, and the plan did not catch this.

- No parameter was created, and no state lock remained.
- Terraform saved a dev state file with no resources and one output containing the rejected name. The
  second apply updated both.
- The fix uses `/platform/dev/`. The `ssm-parameter` module now rejects reserved names before planning,
  and `scripts/validate.sh` runs tests for this rule.
- Both dev roles allowed access only to the old path, so their policies were updated before the second
  apply.

### Fix and second dev apply

- [Pull request #2](https://github.com/alanray31/awsrepo/pull/2) was merged as `1c6b9bf` after its checks passed. The checks on `main`
  also passed.
- The approved bootstrap apply changed only the parameter path in the two role policies. The first
  automated check stopped before the apply because the plan listed drift on both role resources. Each
  role now listed its existing inline policy, and its empty tags had changed from `null` to `{}`.
  Neither role resource was going to change. The check was updated to allow only those exact
  differences, and it passed before the apply.
- GitHub and a local run produced the same dev plan fingerprint:
  `f1cc5d2381b59352d4445ae48572f1e328265d77d893d74d14a0be6b0841b26c`.
- The approved dev apply was started once and succeeded. `DEV_APPROVED_PLAN` was then deleted.

## Phase status

| Phase | Status | Result |
|---|---|---|
| 1. Discovery | PASS | Checked macOS 27.2.1, Apple M3 Max, tools, shell files, GitHub, and AWS. Backed up the shell files. |
| 2. Tools | PASS | All required tools are installed. Docker, Terragrunt, and Copilot were left out. |
| 3. VS Code | PASS | Installed all 10 requested extensions and added workspace settings. |
| 4. GitHub | PASS | Signed in as `alanray31` and cloned the repository. Pull requests #1 and #2 were merged after approval. |
| 5. AWS | PASS | Local sign-in uses temporary credentials. GitHub OIDC sign-in works with both dev roles, and their policies use the new parameter path. |
| 6. Terraform structure | PASS | Added the configurations, provider lock files, and scripts. All 4 root configurations validate. |
| 7. Remote state | BLOCKED | Bootstrap and dev state work, with encryption, versioning, and locking. Extra deletion protection needs a decision from the owner. |
| 8. GitHub Actions | BLOCKED | The checks, plan, and apply workflows all pass. Required reviewers cannot be enforced, so there is no production workflow. |
| 9. Modules | PASS | All 17 service modules and the SSM module validate and pass security scans. None of the service modules are used or deployed. |
| 10. Testing | PASS | The second dev apply, health check, separate AWS checks, and follow-up plan passed. The first apply failed, as described above. |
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
| Terraform init (with the S3 backend) | PASS for bootstrap and dev |
| TFLint, ShellCheck, and actionlint | PASS |
| Deployment safeguard tests | PASS: 11 of 11, using fake AWS and Terraform commands |
| Parameter name tests | PASS: 4 of 4, locally and on GitHub, using a mock provider |
| Trivy secret scan (whole repository) | PASS |
| Trivy misconfiguration scan (`terraform/`, medium severity and above) | PASS |
| Checkov (`terraform/`) | PASS on GitHub: 178 passed, 0 failed, 0 skipped. With the ignored `terraform.tfvars`, the local scan reports `CKV_AWS_358`; see the [operations guide](operations.md). A CI pass does not verify that rule. |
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
| Bootstrap policy update | PASS: 0 added, 2 changed, 0 destroyed (commit `1c6b9bf`); only the path changed in each live policy, and trust did not change |
| Bootstrap follow-up plan after the update | PASS: no changes |
| Second dev plan | PASS: 1 to create and 1 output to update, commit `1c6b9bf`, [run 46540330278](https://github.com/alanray31/awsrepo/actions/runs/46540330278) |
| Second dev apply | PASS: [run 46540686598](https://github.com/alanray31/awsrepo/actions/runs/46540686598) |
| Dev health check | PASS: in the same run, parameter version 1 |
| Parameter in AWS | PASS: Standard `SecureString` with the expected value, `alias/aws/ssm` encryption, and the expected 3 tags; created by the apply role |
| Dev state in AWS | PASS: serial 2 with 1 resource, encrypted and versioned; no lock file remained after the apply |
| Dev follow-up plan | PASS: no resource changes on GitHub, [run 46540847244](https://github.com/alanray31/awsrepo/actions/runs/46540847244); a local plan also showed no output changes |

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

Completed after approval: merging pull requests #1 and #2, creating and updating the dev roles, setting
the repository variables, and running the dev plans and applies. No apply approval is currently set.

1. Add MFA to `alanray`. It still had none just before the bootstrap policy update.
2. Decide separately on state bucket deletion protection, the unused access key, the older staging
   roles, the extra OIDC provider, setting up Identity Center, and how to enforce production approval.
3. Confirm that the original Keytouch state and its private backup still exist.

See the [operations guide](operations.md) for deployment, rollback, and state recovery.
