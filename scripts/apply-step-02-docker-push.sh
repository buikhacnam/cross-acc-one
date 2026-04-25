#!/usr/bin/env bash
# Step 2 (README): Build the app image and push to shared ECR (dev + prod repositories).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROFILE="${CROSS_ACC_1_PROFILE_SHARED:-shared}"
REGION="${CROSS_ACC_1_REGION:-ap-southeast-1}"

ACCOUNT_ID="$(aws sts get-caller-identity --profile "$PROFILE" --query Account --output text)"
REGISTRY="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"

echo "Using profile=$PROFILE account=$ACCOUNT_ID region=$REGION"

cd "$ROOT/app"
docker build -t cross-acc-1-api:latest .

aws ecr get-login-password --region "$REGION" --profile "$PROFILE" \
  | docker login --username AWS --password-stdin "$REGISTRY"

for REPO in cross-acc-1-app-dev cross-acc-1-app-prod; do
  IMAGE="${REGISTRY}/${REPO}:latest"
  docker tag cross-acc-1-api:latest "$IMAGE"
  docker push "$IMAGE"
  echo "Pushed $IMAGE"
done

echo
echo "Next: scripts/apply-step-03-dev-prod.sh"
