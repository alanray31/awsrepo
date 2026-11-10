# Keytouch Terraform

Account: `856551316572`. Region: `us-east-1`.

Status: migration **complete** following explicit approval. Both CloudFormation
stack records were deleted with every underlying resource retained. Terraform
now manages 20 staging resources and 19 production resources, and both final
plans report no changes. CloudFormation deletion events confirm all 13 staging
and 18 production resources were retained. Lambda package hashes are unchanged.
The production catalog and staging storefront returned HTTP 200. See
`migration-status.json` for the recorded checks and state file locations.

`staging/` manages the resources from `keytouch-cards-staging`; `prod/` manages
the resources from `keytouch-cards-prod`. The NFL stacks and resources outside
these two CloudFormation stacks are outside this migration. Existing resource
IDs, URLs, data, permissions, and Lambda packages are preserved.

## Sign in and use Terraform

From the repository root:

```sh
aws login --profile keytouch-login --region us-east-1
terraform -chdir=infra/terraform/staging init
terraform -chdir=infra/terraform/staging plan
terraform -chdir=infra/terraform/prod init
terraform -chdir=infra/terraform/prod plan
```

The provider uses `../aws-config` to export temporary credentials from the CLI
session and rejects credentials for any other account. No access keys are
stored in the Terraform configuration. Run commands without overriding AWS
credential environment variables.

## State and resource protection

### GitHub repository

Commit the Terraform configuration, import manifests, migration scripts,
documentation, and both `.terraform.lock.hcl` files. Keep state files, saved
plans, `.migration/` snapshots, and downloaded provider binaries out of Git;
the Terraform `.gitignore` excludes these. The repository root `.gitignore`
also excludes `exports/`, which contains the private backup ZIP.

GitHub stores the configuration; this setup still uses local Terraform state.
Do not run Terraform applies from GitHub Actions until a shared state backend
and AWS authentication for the workflow have been configured.

Each environment has its own local `terraform.tfstate`. State, plans, and
discovery snapshots are excluded from Git. Keep secure backups of both state
files and the `.migration/imported.tfstate` snapshots; losing the state requires
reimporting the resources. This setup does not yet use a shared remote backend.
Coordinate Terraform changes from this checkout until a remote backend is set up.

All resources have `prevent_destroy = true`. Resource settings were generated
from the live account, including differences from `infra/stack.yaml`. IDs are
intentionally fixed during adoption. Review configuration and dependency
references before attempting future resource replacements.

Lambda code source arguments are ignored during adoption because AWS does not
return the original S3 source during import, and staging has received releases
outside CloudFormation. Terraform manages Lambda configuration while the
application release process manages its code. `deploy.sh` reads staging resource
names from Terraform outputs and releases code directly with the Lambda API.
It no longer creates or updates CloudFormation stacks. The migration does not
run the application deployment script or publish a release.

To manage future Lambda packages through Terraform instead, set the correct
immutable S3 key and source hash and remove the Lambda code `ignore_changes`
entries in a reviewed release change. The metric filters also ignore their
optional `unit` value because AWS omits it and the provider default would
otherwise introduce an unnecessary update.

## Migration workflow

`manifest.json` maps each CloudFormation resource to its Terraform address and
import ID. S3 settings and IAM inline policies are separate Terraform resources.
The initial expected totals are 20 staging imports and 19 production imports.

The migration scripts perform these checks and steps for one environment:

1. Verify the account and a plan with complete import coverage and zero creates,
   updates, replacements, or deletes.
2. Prepare a CloudFormation change set adding `DeletionPolicy: Retain` and
   `UpdateReplacePolicy: Retain` to every resource, preserving every property.
3. Execute that retention-only change set and verify its live template and
   physical resource IDs.
4. Apply the import-only Terraform plan and save an independent state backup.
5. Delete the CloudFormation stack record with all resources retained.
6. Verify the final Terraform plan has no changes.

Preparation files and change-set details are stored in each environment's
ignored `.migration/` directory. Run staging first, then production:

```sh
# Historical workflow: all commands below have already completed.
# Do not rerun them or rediscover these deleted CloudFormation stacks.
python3 infra/terraform/discover.py
/opt/homebrew/opt/awscli/libexec/bin/python infra/terraform/prepare_retention.py
python3 infra/terraform/handoff.py prepare staging
python3 infra/terraform/handoff.py prepare prod

# These commands perform the actual ownership handoff.
python3 infra/terraform/handoff.py execute staging
python3 infra/terraform/handoff.py execute prod
```

`prepare_retention.py` uses the AWS CLI's bundled CloudFormation YAML parser to
preserve intrinsic functions. Each handoff stops if it finds a changed source
template, an unsafe plan, a resource replacement, a property change, or
incomplete retention/import coverage. If interrupted, inspect the saved
change-set, stack status, and Terraform state before continuing; do not blindly
rerun discovery or recreate a deleted stack.

The original `infra/stack.yaml` is retained as historical source. Deploying it
after the handoff would create competing infrastructure. Use Terraform for
infrastructure changes and `deploy.sh` for staging application releases.

References: [HashiCorp migration guidance](https://docs.hashicorp.com/validated-patterns/terraform/migrate-from-cloudformation)
and [AWS Retain policy behavior](https://docs.aws.amazon.com/AWSCloudFormation/latest/TemplateReference/aws-attribute-deletionpolicy.html).
