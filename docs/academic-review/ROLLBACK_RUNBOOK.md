# Rollback runbook

Rollback changes only the academic-review resources. Never remove existing
Identity Center users, direct assignments, customer Cognito pools, website
resources, or shared state.

1. Stop new portal sign-ins by disabling the dedicated Cognito app client or
   user pool after recording the approved action.
2. Disable each professor's portal user and revoke refresh tokens. Existing
   five-minute access tokens expire within their configured lifetime.
3. Remove professor membership from the dedicated Cognito group. Do not alter
   the AWS Identity Center assignments.
4. Revert the portal code through a reviewed Be-Fierce PR. Its deployment
   restores prior application code; it does not delete S3 content.
5. If infrastructure removal is separately approved, create and review a
   targeted Terraform plan using the existing Be-Fierce state. Terraform
   `prevent_destroy` guards must not be bypassed casually. Preserve the portal
   DNS/certificate renewal records until the domain is no longer in use.
6. Verify `be-fierce.com`, `keytouch.me`, their existing APIs, and customer
   authentication remain operational.
7. Record the revocation and verification timestamps without including
   credentials or personal data.

No professor access expiration date was provided. Configure it only after the
academic review period is confirmed; do not invent a semester end date.
