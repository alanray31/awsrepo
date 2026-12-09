# Academic review access

## Status

Discovery and implementation preparation are complete. No AWS resources were
created or changed, no invitations were sent, and neither application was
deployed. The changes are isolated on feature branches for review.

## Existing AWS access

The two professor identities and their direct account assignments already
exist in IAM Identity Center. They use the existing `AlanrayReadOnlyNoSecrets`
permission set. This work does not change those users, assignments, or the
permission set. Identity Center has no professor group, and mailbox ownership,
invitation delivery, acceptance, and MFA enrollment have not been verified.

## Portal proposal

The existing Be-Fierce S3/CloudFront site cannot execute PHP, and its
CloudFront distribution is not managed by the repository's Terraform. The
additive portal proposal therefore uses a separate `review.be-fierce.com`
regional API Gateway custom domain and a PHP-FPM Lambda. A dedicated Cognito
user pool enforces invitation-only enrollment and TOTP MFA. Professor
application access is separate from AWS Identity Center access.

Portal source browsing uses a generated allowlist of public source files pinned
to repository commit IDs. It does not expose Terraform state, plan files,
credentials, customer records, or secret values. The portal Lambda role can
write only to its own CloudWatch log group; it has no permissions to inspect
other AWS resources.

The portal is not deployed. The preferred `/professor/` path is not used
because it would require changing the unmanaged production CloudFront
distribution. The proposed URL is not usable until a reviewed infrastructure
plan is approved and applied.

## Documents

- [Professor access guide](./PROFESSOR_ACCESS_GUIDE.md)
- [AWS identity architecture](./AWS_IDENTITY_ARCHITECTURE.md)
- [AWS permission matrix](./AWS_PERMISSION_MATRIX.md)
- [Terraform reconciliation](./TERRAFORM_RECONCILIATION.md)
- [PHP portal architecture](./PHP_PORTAL_ARCHITECTURE.md)
- [Security review](./SECURITY_REVIEW.md)
- [Sanitized resource inventory](./RESOURCE_INVENTORY.md)
- [Deployment runbook](./DEPLOYMENT_RUNBOOK.md)
- [Rollback runbook](./ROLLBACK_RUNBOOK.md)
- [QA results](./QA_TEST_RESULTS.md)
- [Change report](./CHANGE_REPORT.md)
- [Draft professor welcome email](./PROFESSOR_WELCOME_EMAIL.md)

## Manual gates

1. Verify both professor email addresses through an authoritative source.
2. Confirm the Cognito hosted-login prefix is unused.
3. Review the saved Terraform plan; reject unexpected destructive, replacement,
   or unrelated modifications.
4. Approve the infrastructure apply and subsequent portal deployment through
   the established repository process.
5. Send the AWS-generated invitation and separate welcome email only after
   verification and approval. Record delivery and acceptance separately.
