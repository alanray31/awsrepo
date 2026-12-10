#!/usr/bin/env bash
# Deploy the be-fierce.com homepage from this folder (run in AWS CloudShell).
# Dry run by default. To publish: EXECUTE=YES ./deploy.sh
# Rollback: ROLLBACK=<timestamp> EXECUTE=YES ./deploy.sh
set -euo pipefail
cd "$(dirname "$0")"

BUCKET="be-fierce.com"
DIST="E6YH1B970LP8F"
ACCOUNT_EXPECTED="856551316572"
ALERTS_URL="https://alerts.be-fierce.com/alerts.php"
ALERTS_FALLBACK="https://d2370yoijdsyc7.cloudfront.net/alerts.php"

account=$(aws sts get-caller-identity --query Account --output text)
arn=$(aws sts get-caller-identity --query Arn --output text)
echo "Identity: $arn"
if [ "$account" != "$ACCOUNT_EXPECTED" ]; then echo "STOP: account $account is not $ACCOUNT_EXPECTED"; exit 1; fi

run() { if [ "${EXECUTE:-}" = "YES" ]; then echo "+ $*"; "$@"; else echo "[dry run] $*"; fi; }

if [ -n "${ROLLBACK:-}" ]; then
  run aws s3 cp "s3://$BUCKET/deployment-backups/$ROLLBACK/index.html" "s3://$BUCKET/index.html" --content-type "text/html; charset=utf-8"
  run aws cloudfront create-invalidation --distribution-id "$DIST" --paths "/" "/index.html"
  exit 0
fi

# Use the alerts subdomain if it is live, otherwise the lab site's CloudFront address.
page=$(mktemp)
cp index.html "$page"
if curl -fsS -o /dev/null --max-time 10 "$ALERTS_URL"; then
  echo "Alerts link: $ALERTS_URL"
else
  echo "Alerts subdomain not live yet; linking to $ALERTS_FALLBACK"
  sed -i "s#$ALERTS_URL#$ALERTS_FALLBACK#g" "$page"
fi

ts=$(date -u +%Y%m%dT%H%M%SZ)
run aws s3 cp "s3://$BUCKET/index.html" "s3://$BUCKET/deployment-backups/$ts/index.html"
for f in assets/*.jpg; do
  run aws s3 cp "$f" "s3://$BUCKET/$f" --content-type image/jpeg --cache-control "public,max-age=86400"
done
run aws s3 cp "$page" "s3://$BUCKET/index.html" --content-type "text/html; charset=utf-8" --cache-control "public,max-age=300"
run aws cloudfront create-invalidation --distribution-id "$DIST" --paths "/" "/index.html"
echo "Backup timestamp: $ts  (rollback: ROLLBACK=$ts EXECUTE=YES ./deploy.sh)"
