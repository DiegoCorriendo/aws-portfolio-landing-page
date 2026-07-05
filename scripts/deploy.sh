#!/usr/bin/env bash
#
# Local build + deploy helper — mirrors what the GitHub Actions workflow does.
# Useful for iterating from a laptop without waiting for a push.
#
# Prerequisites:
#   - Node 20+ and npm installed (for the Vite build)
#   - aws CLI configured (profile with s3:PutObject, s3:DeleteObject,
#     cloudfront:CreateInvalidation on the stack's resources)
#   - jq installed (optional; not required here, terraform output -raw is used)
#
# Usage:
#   scripts/deploy.sh
#   scripts/deploy.sh --skip-build         # deploy the existing website/dist
#   scripts/deploy.sh --skip-invalidation  # upload only
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
INFRA_DIR="$ROOT/infra"
WEBSITE_DIR="$ROOT/website"

SKIP_BUILD=0
SKIP_INVALIDATION=0
for arg in "$@"; do
  case "$arg" in
    --skip-build) SKIP_BUILD=1 ;;
    --skip-invalidation) SKIP_INVALIDATION=1 ;;
    *) echo "Unknown arg: $arg"; exit 2 ;;
  esac
done

if [ "$SKIP_BUILD" -eq 0 ]; then
  echo "==> Installing dependencies (npm ci) in $WEBSITE_DIR"
  npm --prefix "$WEBSITE_DIR" ci
  echo "==> Building the Svelte portfolio (vite build)"
  npm --prefix "$WEBSITE_DIR" run build
fi

if [ ! -f "$WEBSITE_DIR/dist/index.html" ]; then
  echo "ERROR: $WEBSITE_DIR/dist/index.html not found. Run without --skip-build."
  exit 1
fi

echo "==> Reading outputs from terraform ($INFRA_DIR)"
cd "$INFRA_DIR"
BUCKET_NAME=$(terraform output -raw s3_bucket_name)
DISTRIBUTION_ID=$(terraform output -raw cloudfront_distribution_id)
echo "    S3 bucket         : $BUCKET_NAME"
echo "    CloudFront dist id: $DISTRIBUTION_ID"

echo "==> Syncing hashed assets (long cache)"
aws s3 sync "$WEBSITE_DIR/dist/" "s3://$BUCKET_NAME/" \
  --delete \
  --cache-control "public, max-age=31536000, immutable" \
  --exclude "index.html"

echo "==> Uploading index.html (short cache)"
aws s3 cp "$WEBSITE_DIR/dist/index.html" "s3://$BUCKET_NAME/index.html" \
  --cache-control "public, max-age=60"

if [ "$SKIP_INVALIDATION" -eq 1 ]; then
  echo "==> --skip-invalidation passed; not invalidating CloudFront."
  exit 0
fi

echo "==> Creating CloudFront invalidation (/*)"
INVALIDATION_ID=$(aws cloudfront create-invalidation \
  --distribution-id "$DISTRIBUTION_ID" \
  --paths "/*" \
  --query 'Invalidation.Id' --output text)
echo "    Invalidation id: $INVALIDATION_ID"
echo "==> Waiting for invalidation to complete (typically 1-3 minutes)…"
aws cloudfront wait invalidation-completed \
  --distribution-id "$DISTRIBUTION_ID" \
  --id "$INVALIDATION_ID"
echo "==> Done. Portfolio is live globally."