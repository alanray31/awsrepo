# QA test results

## Baseline checks completed during discovery

| Check | Result | Evidence |
|---|---|---|
| AWS identity | PASS | Account `856551316572` confirmed |
| Be-Fierce apex | PASS | HTTP 200 before portal changes |
| Keytouch apex | PASS | HTTP 200 before portal changes |
| Be-Fierce `www` | FAIL (pre-existing) | TLS handshake failed; existing certificate/alias issue |
| Identity email verification | BLOCKED | Public directory lookup did not verify proposed email addresses |
| Terraform drift plan | NOT TESTED | Existing state was not read or initialized |
| Portal deployment | NOT TESTED | No AWS writes or production deployment |

## Portal checks

| Check | Result | Evidence |
|---|---|---|
| Be-Fierce deployment manifest/PHP syntax | PASS | `python3 scripts/deploy.py check` |
| Be-Fierce Python and portal tests | PASS | `python3 -m unittest discover -s tests -v` — 92 tests |
| Portal JavaScript syntax | PASS | `node --check backend/professor-portal/public/assets/portal.js` |
| Terraform formatting/validation | PASS | `terraform fmt -check -recursive infra`; `terraform -chdir=infra validate` |
| Workflow/shell lint | PASS | `actionlint`; `shellcheck scripts/*.sh` |
| Be-Fierce repository secret/misconfiguration scan | PASS | Trivy; no findings |
| Pinned source index | PASS | Every indexed file fetched from its pinned commit, SHA-256 verified, and secret-scanned |
| Portal package | PASS | `python3 scripts/deploy.py package`; generated ZIP is ignored |
| PHP browser/integration behavior | NOT TESTED | No deployed endpoint or browser session |
| Terraform saved plan / drift | NOT TESTED | Existing remote state not initialized or inspected |
| Invitation/MFA enrollment | NOT TESTED | Addresses unverified; no users invited |

The Terraform plan, IAM permission simulation, MFA enrollment, invitation
delivery, deployed HTTPS behavior, and website post-deployment regression
remain **NOT TESTED** until the applicable approval and deployment.
