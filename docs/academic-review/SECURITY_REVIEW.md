# Security review

## Findings and controls

| Area | Finding or control | Status |
|---|---|---|
| Existing CloudFront site | S3-only origin does not execute PHP; production distribution is unmanaged | Documented; unchanged |
| Portal authentication | Dedicated Cognito pool, admin-only accounts, TOTP MFA, OAuth code + PKCE | Implemented in code/IaC proposal; not deployed |
| Portal authorization | API Gateway JWT authorizer plus verified-email and Cognito-group check | Implemented; PHP authorization/routing tests pass |
| Source access | Fixed allowlist, pinned commits, content hashes, 256 KiB limit, escaped rendering | Implemented; live fetch not tested |
| AWS runtime access | Portal Lambda role limited to its log group | Implemented in Terraform; IAM plan not run |
| Secrets and state | No state, saved plan, credential, secret value, customer record, or payment data in portal source bundle | Source filtering and repository scans pass; no findings |
| Website regression | Be-Fierce and Keytouch public homepages previously returned HTTP 200 | Baseline only; post-change checks not run |
| `www.be-fierce.com` | Existing TLS negotiation failure; DNS points at distribution but alias/certificate attachment is missing | Pre-existing issue; not changed |
| Windows lab Terraform | Trivy reports unrestricted egress rules (`AWS-0104`), missing VPC Flow Logs (`AWS-0178`), and a CloudFront distribution without access logging (`AWS-0010`) or WAF (`AWS-0011`) in the separately maintained lab sources | Pre-existing; lab infrastructure is outside this change and was not modified |
| Source secret scan | No findings in the pinned source files | PASS; each file was retrieved from its pinned public commit, digest-checked, and scanned |
| Email identity | Proposed professor addresses not confirmed by an authoritative directory | **BLOCKED** for invitations |
| Terraform drift | Existing Be-Fierce remote state not planned or inspected | **NOT TESTED** |

## Deployment gates

Completed before PR: source filtering review, repository secret/misconfiguration
scan, pinned-source hash and secret scan, and anonymous/unverified/group and
source-integrity PHP tests.

Still required before deployment: confirm the pinned Bref runtime layer is
supported, validate the Cognito pool/client/domain/MFA in a reviewed Terraform
plan, inspect the existing remote state and exact saved plan, and reject
unexpected replacements, deletions, or unrelated changes. After an approved
deployment, test wrong-group denial, live TOTP sign-in, logout, source fetching,
and site health.

No production penetration test, AWS simulation, or live portal test has been
performed. The existing Windows lab findings are documented for follow-up in
that repository; they were not altered as part of this portal change.
