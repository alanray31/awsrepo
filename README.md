# Keytouch AWS Terraform

Terraform configuration for Keytouch staging and production in AWS account `856551316572`, region `us-east-1`.

See [setup and migration details](infra/terraform/README.md). The completed migration imported 20 staging resources and 19 production resources without infrastructure changes.

Terraform state, AWS credentials, saved plans, migration snapshots, and backup ZIPs are excluded from this repository. State remains on the original workstation and requires its separate private backup. Run Terraform from the original checkout until a shared state backend is configured.

The application release script mentioned in the migration notes remains in the original application checkout. This export contains Terraform configuration and migration tooling.
