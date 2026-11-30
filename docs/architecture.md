# Architecture and security

## Scope

| Path | Manages | State | Pipeline |
|---|---|---|---|
| `infra/terraform/{staging,prod}` | Live Keytouch resources | Local, on the original workstation only | Never run |
| `terraform/bootstrap` | Dev GitHub Actions roles | `awsrepo/bootstrap/terraform.tfstate` | Run manually by an administrator |
| `terraform/environments/dev` | One SSM Standard parameter | `awsrepo/dev/platform.tfstate` | Manual plan and apply |
| `terraform/environments/{staging,prod}` | Nothing | Keys reserved as `awsrepo/<env>/platform.tfstate` | None |

State is stored in the existing `tfstate-856551316572-us-east-1` bucket, which this code does not manage.
The existing staging roles use `awsrepo/staging/terraform.tfstate`. The new code never uses that key.

## Authentication

**GitHub Actions** uses short-lived OIDC credentials. There are no stored AWS keys. Each dev role requires all of the following:

- Audience: `sts.amazonaws.com`
- Subject: `repo:alanray31@120446926/awsrepo@1452195685:ref:refs/heads/main`
- Workflow: that role's own workflow file on `main`

This repository uses GitHub's immutable subject format. The existing `awsrepo-terraform-plan` and
`awsrepo-terraform-apply` staging roles expect the older format, so this repository cannot currently
assume them. They are unchanged.

Do not add an `environment:` key to the dev plan or apply job. It changes the subject, so AWS sign-in would fail.

**Local access** uses temporary credentials. Add MFA to your IAM user, then run
`aws login --profile awsrepo-admin --region us-east-1`. Do not use the root user or create access keys.
Identity Center is the better long-term choice, but it has no users or permission sets yet.
Before running the scripts, set `AWS_PROFILE`, `EXPECTED_AWS_ACCOUNT_ID`, and `TF_STATE_BUCKET`.

## IAM permissions

| Access | Plan role | Apply role |
|---|---|---|
| List the dev state and lock keys | Yes | Yes |
| Dev state object | Read | Read and write |
| Dev lock object | Read, write, and delete | Read, write, and delete |
| `/platform/dev/*` parameters | Read | Read, create, update, and tag |
| Delete parameters | No | No |
| List parameter metadata in this account and region | Yes | Yes |
| IAM and other AWS services | No | No |

`ssm:DescribeParameters` returns metadata, not values. The AWS provider needs it, and it covers all
parameters in the account and region.

The dev parameter is a `SecureString` encrypted with the AWS-managed `aws/ssm` key, so neither role
has its own KMS permissions. A customer managed key would require them. The apply role has
created and read this parameter, and the plan role has read it, without any extra KMS permissions.

Parameter names use `/platform/` because SSM reserves names that start with `aws` or `ssm`, in any
letter case. That includes `/awsrepo/`. The `ssm-parameter` module rejects these names.

## Deployment safeguards

- Pull requests run checks only. They have no AWS access.
- The plan and apply workflows can only be started manually on `main`, and dev runs cannot overlap.
- Apply requires the reviewed commit SHA and plan fingerprint, stored in the `DEV_APPROVED_PLAN`
  repository variable. The workflows take no typed inputs.
- Apply creates a new plan. It stops if that plan's fingerprint differs or if it would delete, replace, or forget a resource.
- Summaries list resource addresses and actions, but no values. Plan files are never uploaded.
- Scripts stop if they are signed in to the wrong AWS account.
- Actions are pinned to commit SHAs, tool downloads to checksums, and Checkov's dependencies to hashes.

## Known limits

- **Main branch:** GitHub reported that rulesets are unavailable for this private repository on its
  current plan, and `main` has no branch protection. Anyone who can push to `main` can change the
  workflows that use the dev roles. Limit write access and review every change to `main`.
- **Approval:** A required reviewer cannot be enforced for this private repository on GitHub Free, Pro,
  or Team. The fingerprint confirms which plan was reviewed, but it is not independent approval.
  Do not add a production deployment until GitHub can enforce approval.
- **State bucket:** It has versioning, SSE-S3 encryption, public access blocking, and a TLS-only policy.
  No bucket policy statement protects it from accidental deletion. Adding one requires approval.
- **Extra OIDC provider:** The provider URL ending in `/` looks like a mistake. Neither existing
  `awsrepo` role uses it. Check whether any other role does before proposing its removal.

## Modules

| Area | Modules | Main cost considerations |
|---|---|---|
| Network and compute | `network`, `ec2-instance`, `windows-server` | Instances, storage, and flow logs; Windows costs more |
| Web | `s3-bucket`, `cloudfront`, `route53-records`, `acm-certificate` | Storage, traffic, replica bucket and transfer, and WAF (billed per web ACL, rule, and request) |
| Applications | `lambda-function`, `http-api` | Requests, run time, and logs |
| Data | `dynamodb-table`, `rds-instance` | Multi-AZ RDS is billed hourly |
| Security | `iam-role`, `secret` | Monthly charge per secret, plus rotation |
| Operations | `cloudwatch`, `sns-topic`, `budget` | Logs, alarms, and notifications |
| AI | `bedrock-access` | Per-token charges; the module only grants access |
| Pipeline test | `ssm-parameter` | Standard parameters have no additional storage charge |

The modules are starting points, not finished applications. They have passed validation and security
scans but have never been deployed. They expect KMS keys, log buckets, roles, and other dependencies
to exist already. Customer managed KMS keys add a monthly charge. Check current AWS prices before
using a module.
