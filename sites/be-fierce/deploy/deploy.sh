#!/usr/bin/env bash
# Deploys the built Be Fierce site (dist/) to the existing be-fierce.com bucket.
#
#   deploy/deploy.sh            # dry run: checks identity, shows what would change
#   deploy/deploy.sh --apply    # backs up, uploads, invalidates
#
# Safety:
# - Stops unless the AWS account is 856551316572 and the profile is alanray-admin
#   (override the profile with AWS_PROFILE only if you mean to).
# - Never deletes anything. /nfl/, /image/, /assets/, /Polly/, /polly/ and every other
#   existing object are left alone; only files from dist/ are written.
# - Before writing, copies every object that will be overwritten to
#   s3://be-fierce.com/deployment-backups/<timestamp>/ (the bucket is also versioned).
# - Hashed files under /static/ are cached for a year; HTML is revalidated every minute.
set -euo pipefail

BUCKET="be-fierce.com"
DIST_ID="E6YH1B970LP8F"
ACCOUNT="856551316572"
export AWS_PROFILE="${AWS_PROFILE:-alanray-admin}"
export AWS_REGION="us-east-1"
APPLY=false
[[ "${1:-}" == "--apply" ]] && APPLY=true

cd "$(dirname "${BASH_SOURCE[0]}")/.."
[[ -f dist/index.html ]] || { echo "dist/ is missing. Run: npm ci && npm run build" >&2; exit 1; }

echo "== Preflight"
ident="$(aws sts get-caller-identity --output json)"
acct="$(jq -r .Account <<<"$ident")"
arn="$(jq -r .Arn <<<"$ident")"
echo "Identity: $arn (profile $AWS_PROFILE)"
[[ "$acct" == "$ACCOUNT" ]] || { echo "STOP: account $acct is not $ACCOUNT" >&2; exit 1; }
[[ "$arn" != *":root" ]] || { echo "STOP: refusing to deploy with root credentials" >&2; exit 1; }
aws s3api head-bucket --bucket "$BUCKET" >/dev/null
aws cloudfront get-distribution --id "$DIST_ID" --query 'Distribution.Status' --output text >/dev/null

# Route folders: CloudFront serves "<dir>/" as an S3 key, so each page index is also
# written to the "<dir>/" key, the same pattern the NFL Predictor already uses.
mapfile -t files < <(cd dist && find . -type f ! -name '.DS_Store' | sed 's|^\./||' | sort)
declare -a routes=()
for f in "${files[@]}"; do
  if [[ "$f" == */index.html ]]; then routes+=("${f%index.html}"); fi
done

echo "== Plan: ${#files[@]} files + ${#routes[@]} folder keys"
existing=0
for key in "${files[@]}" "${routes[@]}"; do
  if aws s3api head-object --bucket "$BUCKET" --key "$key" >/dev/null 2>&1; then
    echo "  overwrite  $key"; existing=$((existing + 1))
  else
    echo "  new        $key"
  fi
done
echo "Existing objects that will be backed up then replaced: $existing"

if ! $APPLY; then
  echo "Dry run only. Re-run with --apply to deploy."
  exit 0
fi

ts="$(date -u +%Y%m%dT%H%M%SZ)"
backup="deployment-backups/$ts"
echo "== Backup to s3://$BUCKET/$backup/"
for key in "${files[@]}" "${routes[@]}"; do
  if aws s3api head-object --bucket "$BUCKET" --key "$key" >/dev/null 2>&1; then
    aws s3 cp "s3://$BUCKET/$key" "s3://$BUCKET/$backup/$key" --only-show-errors
  fi
done
printf '%s\n' "${files[@]}" "${routes[@]}" > /tmp/bf-deployed-keys.txt
aws s3 cp /tmp/bf-deployed-keys.txt "s3://$BUCKET/$backup/_deployed-keys.txt" --only-show-errors

echo "== Upload"
type_for() {
  case "$1" in
    *.html) echo "text/html; charset=utf-8" ;;
    *.css) echo "text/css; charset=utf-8" ;;
    *.js) echo "application/javascript; charset=utf-8" ;;
    *.svg) echo "image/svg+xml" ;;
    *.png) echo "image/png" ;;
    *.woff2) echo "font/woff2" ;;
    *.woff) echo "font/woff" ;;
    *.xml) echo "application/xml" ;;
    *.txt) echo "text/plain; charset=utf-8" ;;
    *) echo "application/octet-stream" ;;
  esac
}
# Assets first, HTML last, so no page ever points at a file that isn't there yet.
for f in "${files[@]}"; do
  [[ "$f" == *.html ]] && continue
  cache="public, max-age=3600"
  [[ "$f" == static/* ]] && cache="public, max-age=31536000, immutable"
  aws s3 cp "dist/$f" "s3://$BUCKET/$f" --content-type "$(type_for "$f")" --cache-control "$cache" --only-show-errors
done
for f in "${files[@]}"; do
  [[ "$f" == *.html ]] || continue
  aws s3 cp "dist/$f" "s3://$BUCKET/$f" --content-type "text/html; charset=utf-8" --cache-control "public, max-age=60" --only-show-errors
done
for r in "${routes[@]}"; do
  [[ -z "$r" ]] && continue
  aws s3 cp "dist/${r}index.html" "s3://$BUCKET/$r" --content-type "text/html; charset=utf-8" --cache-control "public, max-age=60" --only-show-errors
done

echo "== Invalidate HTML and routes"
paths=("/" "/index.html" "/robots.txt" "/sitemap.xml")
for r in "${routes[@]}"; do [[ -n "$r" ]] && paths+=("/$r" "/${r}index.html"); done
aws cloudfront create-invalidation --distribution-id "$DIST_ID" --paths "${paths[@]}" --query 'Invalidation.Id' --output text

echo "== Verify"
for p in / /fierce-polly/ /about/ /privacy/ /accessibility/ /nfl/ /nfl/data.json /image/index.html; do
  code="$(curl -s -o /dev/null -w '%{http_code}' "https://be-fierce.com$p")"
  echo "  $code  $p"
done
echo "Deployed. Roll back with: deploy/rollback.sh $ts"
