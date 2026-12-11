# Change report

## Implemented in isolated feature worktrees

- `awsrepo`: discovery findings, verified state boundaries, selected integration
  design, and operational gates.
- `be-fierce.com`: an isolated PHP academic portal, Cognito MFA/JWT
  authorization design, a pinned public-source browser, health checks, and
  additive Terraform resources in the existing application root.

## Not changed

- No AWS resources, Identity Center settings, user assignments, passwords,
  invitations, email, production website, CloudFront distribution, Keytouch
  configuration, customer data, or Terraform state.
- No merge or deployment.

## Remaining work

- Create separate pull requests after checks pass.
- Verify professor email ownership and hosted-login prefix availability.
- Review and approve the Be-Fierce Terraform plan before any apply.
- Deploy and perform post-deployment checks only after explicit approval.

## Branch status

The changes are being prepared on `feature/shasta-college-professor-access` in
each existing repository. Pull requests, commits, merge, and deployment are
not yet complete.
