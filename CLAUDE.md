# awsrepo

- `infra/terraform/` manages **live Keytouch staging and production**. Its state is stored only on the
  original workstation. Do not edit it, run Terraform or its Python scripts there, or add it to CI
  without explicit approval. Planning without that state would try to re-import live resources.
- `terraform/` is the separate platform pipeline. Only `dev` can be planned or deployed. Staging and
  prod are intentionally empty.
- Modules in `terraform/modules/` are not deployed unless an environment uses them. Many are billable.
- Get explicit approval before any `terraform apply`, IAM change, cloud resource creation, state
  migration, or merge to `main`. Never run `terraform destroy` or force-push.
- Never print or commit secrets, state, plan files, `*.tfvars`, or `backend.hcl`.
- Run `make check` before proposing changes. Fix findings instead of suppressing them.
- AWS trusts the exact plan and apply workflow filenames on `main`. Renaming one requires an approved
  IAM change.
- Pin GitHub Actions to full commit SHAs and CI tool downloads to checksums. Prefer releases at least
  two weeks old.
