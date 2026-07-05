#!/usr/bin/env bash
#
# One-time helper that creates a cheap S3 bucket for remote Terraform state.
# No DynamoDB table — for a single-dev portfolio project, locking is overkill.
#
# Usage:
#   scripts/bootstrap-backend.sh <state_bucket_name> [region]
#
# After it completes, edit infra/versions.tf and replace CHANGE_ME-tfstate
# with the bucket name you passed, then run `terraform -chdir=infra init`.
set -euo pipefail

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <state_bucket_name> [region]"
  exit 2
fi

STATE_BUCKET="$1"
REGION="${2:-us-east-1}"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/infra-bootstrap"

echo "==> Bootstrapping remote state backend"
echo "    state bucket : $STATE_BUCKET"
echo "    region       : $REGION"

# The bootstrap stack uses local state by design (you can't bootstrap a remote
# backend with itself). terraform.tfstate.local will hold the bootstrap state.
terraform init -input=false

terraform apply -input=false -auto-approve \
  -var="state_bucket_name=$STATE_BUCKET" \
  -var="aws_region=$REGION"

echo
echo "==> Backend ready. Now:"
echo "    1. Edit infra/versions.tf and set"
echo "         bucket = \"$STATE_BUCKET\""
echo "    2. cd ../infra && terraform init"