# Operations

## Set up a workstation

1. Install Homebrew, then run `make install`. The Session Manager plugin may ask for an administrator
   password. Use a regular Terminal window.
2. Run `gh auth login`. If TFLint was not installed in step 1, run `make install` again.
3. Run `make configure`, then `make check`.
4. Optional: run `pre-commit install` to run quick checks before each commit.

`configure-workstation.sh` does not edit shell files. For the initial setup on 2026-11-29, `.zshrc` and
`.zprofile` were backed up to `~/.config-backups/20261129-225100`.

## Create the dev roles (requires approval)

1. Sign in locally with temporary administrator credentials.
2. In `terraform/bootstrap`, copy `terraform.tfvars.example` to `terraform.tfvars` and review it.
   Confirm the subject prefix with `gh api repos/alanray31/awsrepo/actions/oidc/customization/sub`.
3. Set `EXPECTED_AWS_ACCOUNT_ID` and `TF_STATE_BUCKET`, then run `scripts/bootstrap-aws.sh`.
   It only creates a plan.
4. Review the plan. It should create two roles and two inline policies, with no changes or deletions.
5. After approval, run `terraform -chdir=terraform/bootstrap apply bootstrap.tfplan`.
   Then delete `bootstrap.tfplan`.
6. Set these GitHub **repository variables**. They are not secrets:

| Variable | Value |
|---|---|
| `AWS_ACCOUNT_ID` | `856551316572` |
| `AWS_REGION` | `us-east-1` |
| `AWS_DEV_PLAN_ROLE_ARN` | `plan` value from the `role_arns` output |
| `AWS_DEV_APPLY_ROLE_ARN` | `apply` value from the `role_arns` output |
| `TERRAFORM_VERSION` | `1.17.2` |
| `TF_STATE_BUCKET` | `tfstate-856551316572-us-east-1` |

## Deploy to dev

1. Open a pull request, wait for the checks to pass, and review it. Merging requires approval.
2. In GitHub, open **Actions > Terraform plan (dev)** and run the workflow on `main`.
3. Review the summary and the code at that commit. The summary shows resource addresses and actions,
   but not values. To see values, plan locally and keep the output private.
4. After approval, store the reviewed commit and fingerprint, then run **Terraform apply (dev)** on `main`:

   ```sh
   gh variable set DEV_APPROVED_PLAN -R alanray31/awsrepo --body "COMMIT_SHA:PLAN_FINGERPRINT"
   ```

   After the run, remove the approval with `gh variable delete DEV_APPROVED_PLAN -R alanray31/awsrepo`.
5. Confirm that the workflow's health check passed. You can also run `make health-dev` locally.

If the fingerprint no longer matches, the code, state, or live resources may have changed. Run and
review a new plan. Do not bypass the check.

## Environments

Staging and prod are intentionally empty, and the scripts reject both. Before enabling either one:

1. Get approval for its design, IAM roles, and state key.
2. Give it separate plan and apply roles. Do not expand the dev roles.
3. For prod, first make sure GitHub can enforce approval. This requires a plan or repository
   visibility that supports required reviewers. Making this repository public would expose its
   contents and history, so do not do that only to get this feature.
4. If a job uses a GitHub environment, update the role's trusted subject to match.

Moving Keytouch to remote state is a separate project. It needs the original state files, a verified
backup, a no-change plan, and explicit approval.

## Add an AWS application

1. Choose modules, estimate the cost, and list the dependencies they need.
2. Add the modules to `terraform/environments/dev` with app-specific names. Do not reuse names or
   resources from Keytouch, Be-Fierce, or NFL Predictor.
3. Propose only the additional IAM permissions the app needs, limited to its resources where AWS
   supports it. Apply IAM changes through `terraform/bootstrap` after approval.
4. Run `make check`, open a pull request, and follow the dev deployment steps. Update
   `scripts/health-check.sh` to check the new resources.

Adopting an existing resource requires a separate, approved import plan.

## Costs

The SSM Standard parameter has no additional storage charge. State storage, S3 requests, and GitHub
Actions minutes can still add small costs. No AWS budgets were found on 2026-11-29. Consider
approving the `budget` module before adding billable resources. Budgets send alerts but do not stop
spending.

## Troubleshooting

| Problem | What to check |
|---|---|
| `Not authorized to perform sts:AssumeRoleWithWebIdentity` | Run the workflow on `main`. Check its filename, the role ARN variable, and the immutable subject. Make sure the job has no `environment:` key. Do not loosen the trust policy with wildcards. |
| `AccessDenied` during plan or apply | Identify the exact action and resource, then propose the smallest permission needed. |
| Wrong AWS account | Check `AWS_PROFILE` and sign in again. Do not change `EXPECTED_AWS_ACCOUNT_ID` to get past the check. |
| State is locked | Make sure no local or GitHub run is active. See [state recovery](#terraform-state-recovery). |
| Provider checksum error | Run `terraform providers lock -platform=darwin_arm64 -platform=linux_amd64` in that root module, then review the lock file changes. |
| CI tool checksum error | Stop and compare the version and checksum with the official release. Do not skip the check. |
| `Checkov has only N CKV2_AWS graph checks` | Run `make install`, and make sure `~/.local/bin` comes before Homebrew on `PATH`. |
| `No access to reserved parameter name` | SSM reserves names that start with `aws` or `ssm`, including `/awsrepo/`. Use `/platform/<env>/`. |
| Local Checkov reports `CKV_AWS_358` for `bootstrap/main.tf` | Checkov 3.4.11 does not recognize the `@ID` parts of GitHub's immutable subject, which it sees only if the ignored `terraform.tfvars` exists. CI cannot see that value, so a CI pass does not verify the subject. Check that the live trust policies use the exact `repo:alanray31@120446926/awsrepo@1452195685:ref:refs/heads/main` subject with `StringEquals`. Do not skip the check or switch to the older format. |
| `brew: command not found` | On Apple Silicon, run `eval "$(/opt/homebrew/bin/brew shellenv zsh)"`. On Intel, use `/usr/local/bin/brew`. |
| `sudo: a terminal is required` | Run the install in a regular Terminal window. |

## Rollback and recovery

A failed apply may have made some changes, so check AWS and the state before retrying.

1. Stop starting new runs, and let any active apply finish.
2. Run the plan workflow to compare the code, state, and live resources.
3. Revert the faulty commit in a new pull request, then plan, review, and apply it.
4. If the plan would delete or replace anything, the pipeline will stop. Get approval for a separate
   recovery plan. Do not remove the safeguards or `prevent_destroy`.

If the parameter was created but is missing from the state, do not delete it or create it again. Get
approval to import it.

## Terraform state recovery

Changing state or removing a lock requires explicit approval.

1. Stop all runs. Save a private backup of the current state version and record its S3 version ID.
2. **Stale lock:** Confirm that no process holds the lock and that its ID matches the error. After
   approval, run `terraform force-unlock <LOCK_ID>` in that root module.
3. **Damaged or missing state:** List the S3 versions of that exact key. Download the last good version
   privately, then check its `lineage`, `serial`, and resources.
4. After approval, restore that version as a new object version. Do not delete any versions. Run a
   plan, but do not apply until you understand every difference.

Keytouch state cannot be recovered from this bucket. It is stored on the original workstation and in
its separate backups.

## Update tools

- **Homebrew:** Run `brew update`, then `brew outdated`. Upgrade tools one at a time after reading their
  release notes.
- **Terraform:** Update the version and checksum in `scripts/install-ci-tools.sh`, along with the
  `TERRAFORM_VERSION` variable. CI stops if the version and checksum do not match.
- **TFLint:** Update it in both install scripts, and update the checksum in `install-ci-tools.sh`.
  `install-tools.sh` does not replace an installed copy.
- **Trivy and actionlint:** Update the version and checksum in `scripts/install-ci-tools.sh`.
- **Checkov:** Install it with uv, not Homebrew. The Homebrew 3.4.11 package lacks the CKV2 graph
  checks and skips them without warning. `security-scan.sh` stops if too few are available. Update
  the version in `scripts/install-tools.sh`, then use the same version here to regenerate
  `tests/requirements-ci.txt`:

  ```sh
  echo "checkov==3.4.11" | uv pip compile - --generate-hashes --python-version 3.12 \
    --python-platform x86_64-unknown-linux-gnu --only-binary :all: --no-header \
    -o tests/requirements-ci.txt
  ```

- **GitHub Actions:** Find the release's full commit SHA and check the release and commit signature.
  Update the SHA and its version comment.

Run `make check` after each update.
