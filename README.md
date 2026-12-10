# awsrepo

Terraform configuration for Keytouch staging and production in AWS account `856551316572`, region `us-east-1`.

See [setup and migration details](infra/terraform/README.md). The completed migration imported 20 staging resources and 19 production resources without infrastructure changes.

Terraform state, AWS credentials, saved plans, migration snapshots, and backup ZIPs are excluded from this repository. State remains on the original workstation and requires its separate private backup. Run Terraform from the original checkout until a shared state backend is configured.

The application release script mentioned in the migration notes remains in the original application checkout. This export contains Terraform configuration and migration tooling.

## Terraform platform pipeline

`terraform/` is separate from the live Keytouch configuration in `infra/terraform/`. The pipeline never runs Terraform in `infra/terraform/`, and only the `dev` environment can be planned or deployed.

| Path | Purpose |
|---|---|
| `terraform/bootstrap/` | Dev plan and apply roles for GitHub Actions |
| `terraform/environments/` | Environment configurations; staging and prod are empty |
| `terraform/modules/` | Reusable modules; unused modules are not deployed |
| `scripts/`, `tests/` | Automation and its safeguard tests |
| `sites/be-fierce/` | Be Fierce website and Fierce Polly game (static build; see its README) |
| `.github/workflows/` | Checks, manual dev plan, and manual dev apply |

Run `make help` to list commands, or `make check` to run every check that does not need AWS. See the [architecture and security guide](docs/architecture.md), [operations guide](docs/operations.md), and [deployment report](docs/deployment-report.md).
