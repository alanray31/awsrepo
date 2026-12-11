# Deployment runbook

## Preconditions

- Verify the professor email addresses from an authoritative source or
  confirmed correspondence.
- Confirm the Cognito domain prefix is available.
- Review both feature branches and their secret-scan results.
- Obtain explicit authorization for the Terraform plan and subsequent
  production code release.
- Confirm the account is `856551316572` and region is `us-east-1`.

## Validate and package the PHP portal

From the existing Be-Fierce feature checkout:

```sh
python3 scripts/deploy.py check
python3 -m unittest discover -s tests -v
node --check backend/professor-portal/public/assets/portal.js
python3 scripts/deploy.py package
terraform -chdir=infra fmt -check
terraform -chdir=infra init -backend=false -input=false -lockfile=readonly
terraform -chdir=infra validate
```

For a real plan, use the existing backend, not `-backend=false`, and select the
verified Cognito prefix in a local untracked tfvars file:

```sh
terraform -chdir=infra init
terraform -chdir=infra plan -out=academic-review.tfplan
```

Review the plan actions before any apply. The plan is expected to add isolated
portal resources and make one scoped update to the existing GitHub deployment
role policy so it can publish the portal function code. Reject deletions,
replacements, changes to the live CloudFront distribution, or unrelated
existing resource modifications.

## Release sequence

1. Apply only the approved saved plan through the administrator's established
   process.
2. Verify ACM validation, API custom-domain DNS, Cognito managed login, MFA,
   and anonymous API denial.
3. Add a verified professor as an admin-created Cognito user and group member
   only after separate approval. Record invite initiation, delivery, and
   acceptance independently.
4. Merge the reviewed Be-Fierce PR only through the repository's approved
   release process. The `main` workflow deploys to production.
5. Verify the portal URL and all existing Be-Fierce and Keytouch smoke tests.
6. Reconcile Terraform with the same existing state. Preserve the plan output
   as a controlled operational artifact; never publish it.

The user-facing portal URL remains unavailable until these steps have been
approved and completed.
