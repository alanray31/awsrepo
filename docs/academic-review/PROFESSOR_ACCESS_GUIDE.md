# Professor access guide

## Current status

The two requested identities are present in the existing IAM Identity Center
directory and assigned directly to account `856551316572` through
`AlanrayReadOnlyNoSecrets`. No new user, access key, group, account assignment,
invitation, or password was created by this work.

The proposed email addresses have not been verified against authoritative
Shasta College information or confirmed correspondence. Do not send an
invitation or welcome email until they are verified. No invitation delivery,
acceptance, or MFA enrollment is confirmed.

## AWS console access

After an AWS-generated Identity Center invitation is initiated by an
administrator:

1. Open the AWS access portal URL provided by the administrator. The exact
   tenant URL must be obtained from the existing Identity Center configuration.
2. Sign in with the verified email username and complete the invitation's
   password setup.
3. Enroll an authenticator app if the existing Identity Center controls prompt
   for MFA. MFA enforcement for the existing shared Identity Center instance
   was not changed or verified during this work.
4. Select account `856551316572` and the existing
   `AlanrayReadOnlyNoSecrets` permission set.
5. Use the AWS console only for the allowed metadata and approved S3 assets.
   Secret values, Terraform state, and unrelated application data are excluded.

No long-lived AWS access keys should be created for professors.

## Academic review portal

The proposed portal is `https://review.be-fierce.com/`. It is not deployed and
is not currently available. If approved and deployed, sign-in will use a
separate Cognito invitation and TOTP MFA. The portal credentials are not AWS
console credentials.

The portal will have no public registration. Its application group is
`ShastaCollege-Professors`; users must be manually added only after the email
addresses are verified. Source code is read-only and displayed as escaped text.

## Access support

For access issues, contact the account owner through an already-confirmed
channel. Do not send passwords, MFA codes, access keys, or recovery codes by
email.
