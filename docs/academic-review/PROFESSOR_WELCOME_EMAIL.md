# Draft professor welcome email

**Status: NOT SENT.** Verify the recipient address through authoritative
Shasta College information or confirmed correspondence. The portal is not
deployed, so do not send this message until the deployment URL and
authentication workflow are verified.

---

**Subject:** Read-only academic project review access

Hello Professor,

I am Alan Fleming, and I am preparing an academic review portal for my
technology projects, including a public website, a PHP learning application,
an NFL Predictor, and Keytouch Cards.

AWS access:

- AWS account: `856551316572`
- AWS access portal: `[provide the existing IAM Identity Center access portal URL]`
- Permission set: `AlanrayReadOnlyNoSecrets`
- Sign in using the verified email username and follow AWS's invitation to set
  a password. Complete the MFA enrollment prompt if presented.
- In the portal, select account `856551316572` and the permission set above.
- Do not create access keys or share passwords/MFA codes.

Academic project portal:

- URL: `https://review.be-fierce.com/` **(planned; not available until approved
  and deployed)**
- Sign in with the separate Cognito invitation. The first sign-in requires
  password setup and authenticator-app MFA.
- The portal provides a read-only source browser for approved public
  repositories. It does not contain Terraform state, saved plans, secrets,
  customer records, or payment data.

For access issues, contact me through the verified course or college
communication channel. Please do not send passwords, MFA codes, or recovery
codes by email.

Thank you,

Alan Fleming
