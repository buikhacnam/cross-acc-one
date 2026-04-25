#!/usr/bin/env bash
# Step 5 (README): Force new ECS deployments so tasks retry image pull after ECR policies exist.
set -euo pipefail
REGION="${CROSS_ACC_1_REGION:-ap-southeast-1}"
DEV_PROFILE="${CROSS_ACC_1_PROFILE_DEV:-dev}"
PROD_PROFILE="${CROSS_ACC_1_PROFILE_PROD:-prod}"

aws ecs update-service \
  --cluster cross-acc-1-dev-cluster \
  --service cross-acc-1-dev-api \
  --force-new-deployment \
  --profile "$DEV_PROFILE" \
  --region "$REGION"

aws ecs update-service \
  --cluster cross-acc-1-prod-cluster \
  --service cross-acc-1-prod-api \
  --force-new-deployment \
  --profile "$PROD_PROFILE" \
  --region "$REGION"

echo "Forced new deployment for dev and prod ECS services."
