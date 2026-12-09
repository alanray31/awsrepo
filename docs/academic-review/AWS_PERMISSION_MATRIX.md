# AWS permission matrix

## Existing Identity Center assignment

The following describes the existing `AlanrayReadOnlyNoSecrets` permission set
from the discovery performed for this task. It is not a new policy and was not
modified.

| Area | Existing scope | Status |
|---|---|---|
| AWS resource visibility | Selected metadata and approved S3 asset reads | Existing assignment; no new simulation run |
| Secret values | Explicitly denied | Policy reviewed; runtime retrieval not tested |
| SSM parameter values | Explicitly denied for sensitive values | Policy reviewed; runtime retrieval not tested |
| KMS decryption | Explicitly denied | Policy reviewed; runtime retrieval not tested |
| Terraform state objects | Explicitly denied | Policy reviewed; state contents were not read |
| Logs and data endpoints | Explicitly denied where identified as sensitive | Policy reviewed; runtime retrieval not tested |
| Resource creation or deletion | No write policy was found in the permission set | No live denial simulation run |
| Other accounts | No assignment was created for another account | Not separately tested |
| Access keys | Not generated | Existing user access-key inventory not modified |

The permission set has no attached managed policies. Do not replace it with an
AWS-managed `ReadOnlyAccess` policy without a separate policy review and
effective-permission test; read-only actions can still expose customer data.

## Portal runtime

| Principal | Allowed | Explicitly not granted |
|---|---|---|
| Professor portal user | Read portal overview, allowlisted source, fixed-host site health checks | AWS console actions, writes, arbitrary paths, customer data, payment data, state or secrets |
| PHP Lambda execution role | Create streams and put events in its own 30-day log group | S3, Secrets Manager, SSM, KMS, IAM, EC2, CloudWatch metric reads, or other AWS APIs |
| Be-Fierce GitHub deployment role | Existing website and listed Lambda deployment permissions; portal Lambda code update | Lambda configuration, role changes, IAM changes, resource creation, deletion, or Terraform apply |

The deployment role policy will gain the new Lambda ARN because the existing
Terraform constructs its function allowlist from `deploy.json`. This is an
expected modification to an existing role policy and must be reviewed in the
saved plan.

## Validation still required

No IAM Access Analyzer validation, Identity Center permission simulation, or
negative live request test was run during this preparation. Before access is
expanded, validate the existing policy and simulate both allowed and denied
actions without attempting destructive production operations.
