# Academic review portal: discovery

Status: discovery complete; no portal or AWS changes deployed.

This report records repository and AWS metadata only. Terraform state contents,
credentials, secret values, application data, and customer records were not read.

## Repository and deployment boundaries

The target checkout is `alanray31/awsrepo`, whose `origin` points to
`https://github.com/alanray31/awsrepo.git`. The feature branch is isolated from
`main`. The original checkout contains an untracked nested
`windows-server-2022-lab` repository; it was not copied into or changed from the
feature worktree.

The current `awsrepo` pipeline has separate S3 backend keys for bootstrap and
the dev SSM validation resource. Pull-request checks have no AWS credentials.
Dev plan/apply workflows are manual and limited to `main`; the dev roles are
not authorized to manage Identity Center, CloudFront, EC2, or website content.
The staging and production platform environments are intentionally empty.

The live Keytouch staging and production configurations are under
`infra/terraform/`. They have no remote backend configured and depend on local
state outside this checkout. Those state files were not present at the
documented paths, and the configured `keytouch-login` profile is not available
here. No init, plan, import, or apply was run against these configurations.

AWS metadata also shows the shared state bucket has separate
`be-fierce.com/terraform.tfstate` and `keytouch.me/terraform.tfstate` objects.
These belong to the corresponding application repositories' deployment-role
Terraform roots; they are not state for the `awsrepo` dev or bootstrap roots.
Only object names and metadata were inspected. Do not initialize a new backend,
reuse these keys, or read or modify their state as part of this portal work.

The application repositories have their own OIDC release workflows:

| Repository | Existing deployment | Boundary |
|---|---|---|
| `alanray31/be-fierce.com` | Publishes static site files and Lambda code to the live site on `main` | Its Terraform manages a deployment role, certificate/DNS renewal records, and redirect function; the production CloudFront distribution is not managed by that Terraform. |
| `alanray31/keytouch.me` | Publishes storefront files and Lambda code on `main` | The existing site and API infrastructure remains separate from the `awsrepo` dev pipeline. |

This means `awsrepo` is the authoritative platform/development repository,
but it is not the deployment repository for the live Be-Fierce or Keytouch
application code. Changes to either application's release workflow must use
that application's existing repository and approval path, not a duplicate
pipeline in `awsrepo`.

## Portal hosting constraint

The live `be-fierce.com` distribution currently uses S3 origins and has no PHP
runtime. Its public apex responds successfully, but `www.be-fierce.com` fails
the TLS handshake: DNS directs `www` to the distribution, while the live
distribution has only the apex alias and apex-only certificate configured.
The `be-fierce.com` repository documents the missing `www` alias, certificate,
and redirect-function attachment. No production CloudFront settings were
changed.

The separate Windows lab has a PHP-capable EC2 site behind its own distribution
and repository. It is not currently an origin for `be-fierce.com`. Serving
PHP at `https://be-fierce.com/professor/` therefore requires an approved
hosting and release design that connects a PHP runtime to the existing site;
placing PHP files in the current S3 deployment would not execute them. The
current `awsrepo` dev role cannot make that connection.

## Identity Center status

The account has an active Identity Center instance and the two requested
email-based identities already exist. The existing `AlanrayReadOnlyNoSecrets`
permission set is directly assigned to those users. Its current inline policy
explicitly denies secret-value and Terraform-state reads, and it has no
attached managed policies. No `ShastaCollege-Professors` group exists, and the
users are not assigned through a group. No identity, assignment, or global
authentication setting was changed during this discovery.

The directory usernames alone do not prove mailbox ownership. No invitation
or access email was sent; identity verification and first-login/MFA readiness
remain outstanding. Do not publish email addresses or add them to source code.

## Health and reconciliation limits

- `https://be-fierce.com/` and `https://keytouch.me/` returned HTTP 200.
- `https://www.be-fierce.com/` failed TLS negotiation, as described above.
- The latest recorded `awsrepo` main-branch checks and dev follow-up plan
  succeeded. The GitHub `main` branch is not protected.
- The Keytouch live Terraform state is documented as local, but its files were
  unavailable at the documented locations. A fresh no-drift plan for those
  resources cannot be established from this checkout.
- No Terraform state body, secret value, application record, or production
  credential was accessed. No AWS write, Terraform init/plan/apply, or
  deployment was performed.

## Selected portal integration and remaining deployment gates

The requested scope is to keep platform documentation in `awsrepo` and prepare
an additive change in the existing `be-fierce.com` repository. The portal
design uses a dedicated `review.be-fierce.com` regional API Gateway custom
domain, a PHP-FPM Lambda runtime, and a new Cognito user pool with MFA and
admin-only enrollment. This avoids changing the unmanaged CloudFront
distribution or using the public Windows lab as an origin. Source browsing is
limited to an explicit list of public repository files pinned to commit IDs;
the Lambda role has no AWS resource-read permissions.

The Be-Fierce infrastructure change uses its existing Terraform backend and
release workflow. The portal is not deployed. No production changes are
authorized by this direction alone. The following gates remain:

- Confirm the Cognito hosted-login prefix is unused.
- Verify professor addresses through authoritative Shasta College information
  or confirmed correspondence. The public directory lookup did not verify
  either proposed address.
- Review the Be-Fierce Terraform plan, especially the narrowly scoped
  deployment-role policy addition and new isolated portal resources.
- Confirm TOTP enrollment and email delivery behavior before inviting users.
- Approve and apply the reviewed infrastructure plan before releasing portal
  code. Do not merge a production-deploying change before required review.

The existing Identity Center assignments and permission set remain unchanged.
No invitation, welcome email, AWS write, Terraform plan/apply, or deployment
was performed during discovery or implementation preparation.
