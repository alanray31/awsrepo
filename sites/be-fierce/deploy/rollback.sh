#!/usr/bin/env bash
# Restores the objects a deploy replaced, from s3://be-fierce.com/deployment-backups/<ts>/.
#   deploy/rollback.sh <timestamp>            # dry run
#   deploy/rollback.sh <timestamp> --apply
# Files that were new in that deploy (no backup copy) are listed, not deleted: removing
# them is a separate decision. With versioning on, older versions also remain in S3.
set -euo pipefail

BUCKET="be-fierce.com"
DIST_ID="E6YH1B970LP8F"
ACCOUNT="856551316572"
export AWS_PROFILE="${AWS_PROFILE:-alanray-admin}"
export AWS_REGION="us-east-1"
ts="${1:?usage: deploy/rollback.sh <timestamp> [--apply]}"
APPLY=false
[[ "${2:-}" == "--apply" ]] && APPLY=true

acct="$(aws sts get-caller-identity --query Account --output text)"
[[ "$acct" == "$ACCOUNT" ]] || { echo "STOP: account $acct is not $ACCOUNT" >&2; exit 1; }

prefix="deployment-backups/$ts"
aws s3 cp "s3://$BUCKET/$prefix/_deployed-keys.txt" /tmp/bf-rollback-keys.txt --only-show-errors
mapfile -t keys < /tmp/bf-rollback-keys.txt

restore=() newfiles=()
for k in "${keys[@]}"; do
  [[ -z "$k" ]] && continue
  if aws s3api head-object --bucket "$BUCKET" --key "$prefix/$k" >/dev/null 2>&1; then restore+=("$k"); else newfiles+=("$k"); fi
done
echo "Restore ${#restore[@]} objects from $prefix:"
printf '  %s\n' "${restore[@]}"
echo "New in that deploy (left in place):"
printf '  %s\n' "${newfiles[@]}"
$APPLY || { echo "Dry run only. Add --apply to restore."; exit 0; }

for k in "${restore[@]}"; do
  aws s3 cp "s3://$BUCKET/$prefix/$k" "s3://$BUCKET/$k" --only-show-errors
done
aws cloudfront create-invalidation --distribution-id "$DIST_ID" --paths "/*" --query 'Invalidation.Id' --output text
echo "Rolled back to the state before $ts."
