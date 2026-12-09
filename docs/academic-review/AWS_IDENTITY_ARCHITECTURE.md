# AWS identity architecture

## Existing AWS console identity

AWS account `856551316572` uses an existing IAM Identity Center instance and
identity source. Both requested users already exist with email-style usernames
and have direct account assignments to `AlanrayReadOnlyNoSecrets`. The current
permission set has no attached AWS-managed policies and includes explicit
denies for secret-value and Terraform-state access.

There is no `ShastaCollege-Professors` Identity Center group. This change does
not create one because the existing Identity Center resources are not managed
by the `awsrepo` bootstrap state; that root is intentionally limited to the
development CI roles. Creating a second state or expanding that root would
violate the discovered state and ownership boundaries. Existing direct
assignments are preserved.

Identity Center MFA settings, email delivery, acceptance, and mailbox
ownership were not verified or changed. The public Shasta College directory
lookup did not establish the proposed addresses.

## Separate portal identity

The proposed PHP portal has its own Amazon Cognito user pool. It is not an
identity provider for AWS console access and does not change the existing
`be-fierce-family-users` pool.

- Sign-in uses Cognito managed login with authorization code and PKCE.
- Admin-created users only; public registration is disabled.
- Email is the username; account creation waits for address verification.
- TOTP MFA is required by the dedicated user pool.
- A `ShastaCollege-Professors` Cognito group gates portal API access.
- Access tokens are short-lived; the browser keeps tokens in memory only.
- Logout clears browser memory and requests refresh-token revocation.
- The Lambda role cannot read AWS resources, secrets, or customer data.

The portal's Terraform identity resources are limited to the pool, client,
hosted-login domain, and Cognito group. Terraform does not create professor
identities or send invitations. User creation and group membership remain
explicit administrator steps after verification and approval.
