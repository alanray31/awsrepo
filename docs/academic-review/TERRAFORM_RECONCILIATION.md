# Terraform reconciliation

## Authoritative state boundaries

- `awsrepo` bootstrap and dev have distinct existing S3 state keys. The
  bootstrap root manages the dev GitHub Actions roles only.
- Be-Fierce uses the existing
  `be-fierce.com/terraform.tfstate` key for its current Terraform resources.
- The Be-Fierce production CloudFront distribution is not in that Terraform
  state and remains unmanaged.
- Keytouch live Terraform state is local and unavailable at its documented
  location. Its configuration was not initialized or planned.
- Terraform state object bodies, state versions, and plan files were not read.

## Proposed additive Be-Fierce changes

The isolated change adds a separate regional API Gateway custom domain, a
dedicated Cognito user pool, a PHP-FPM Lambda function, logging, and DNS
validation/alias records to the existing Be-Fierce root and its existing
backend. It does not add a CloudFront origin or modify the existing
distribution, S3 website, customer Cognito pool, or payment application.

The existing deployment role's policy gains the academic Lambda function ARN
from `deploy.json`. This is an intentional in-place IAM policy change; review
the exact diff before approval. The portal Lambda's own role is restricted to
its pre-created log group.

The PHP layer ARN is pinned to Bref's documented PHP 8.4 layer version 25 in
`us-east-1`. Check the upstream supported version and security status before
deployment. The Lambda package must be built with `python3
scripts/deploy.py package`.

## Drift and plan status

No Terraform initialization, refresh-only plan, saved plan, import, or apply
was run for this change. The existing remote state was not inspected. Therefore
no-drift and post-deployment synchronization are **NOT TESTED**.

Before any apply:

1. Use the Be-Fierce checkout and existing backend only.
2. Confirm the Cognito hosted-login prefix is unused.
3. Build the portal ZIP and validate the source index.
4. Generate and save a Terraform plan against the existing Be-Fierce state.
5. Review every action, especially the existing deploy-role policy update.
6. Reject unplanned replacements, deletions, unrelated modifications, or
   changes to the production CloudFront distribution.
7. Apply only the reviewed saved plan with explicit authorization.

Do not initialize `infra/terraform/` in Keytouch from a different host or
create a substitute state.
