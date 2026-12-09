# Sanitized resource inventory

This inventory reports verified architecture and metadata only. It excludes
Terraform state, resource data, secret values, customer records, and
credential-bearing output.

| Resource or system | Region / location | Verified status |
|---|---|---|
| AWS account | `856551316572` | Authenticated account confirmed during discovery |
| Be-Fierce website | `us-east-1` | Apex returned HTTP 200 at baseline |
| Be-Fierce `www` hostname | `us-east-1` | TLS handshake failed at baseline; alias/certificate attachment incomplete |
| Keytouch website | `us-east-1` | Returned HTTP 200 at baseline |
| Be-Fierce CloudFront | `us-east-1` control plane | Existing production distribution is not managed by Be-Fierce Terraform |
| Be-Fierce Terraform state | Existing shared S3 backend | Object metadata/name inspected only; state body not read |
| Keytouch Terraform state | Local state, documented elsewhere | Not present at documented paths; no init or plan run |
| IAM Identity Center | Account `856551316572` | Existing instance; two users already directly assigned to the custom read-only permission set |
| Portal Cognito user pool | Proposed, `us-east-1` | Not created |
| Portal Lambda/API Gateway | Proposed, `us-east-1` | Not created |
| Professor invitations | N/A | Not sent; addresses not authoritatively verified |

The PHP learning lab is a separate repository and environment. It was inspected
read-only and is not proposed as the portal origin.
