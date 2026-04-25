#!/usr/bin/env bash
# Step 4 (README): Second shared apply — set ECR repository policies from dev/prod task_execution_role_arn outputs.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

DEV_ARN="$(cd "$ROOT/terraform/dev" && terraform output -raw task_execution_role_arn)"
PROD_ARN="$(cd "$ROOT/terraform/prod" && terraform output -raw task_execution_role_arn)"

if [[ -z "$DEV_ARN" || -z "$PROD_ARN" ]]; then
  echo "Could not read task_execution_role_arn from dev/prod. Run apply-step-03-dev-prod.sh first."
  exit 1
fi

cd "$ROOT/terraform/shared"
terraform init -input=false

echo "Applying shared with:"
echo "  cross_acc_1_dev_task_execution_role_arn=$DEV_ARN"
echo "  cross_acc_1_prod_task_execution_role_arn=$PROD_ARN"
echo "(Other values still come from terraform.tfvars.)"

EXTRA=(-var="cross_acc_1_dev_task_execution_role_arn=$DEV_ARN" -var="cross_acc_1_prod_task_execution_role_arn=$PROD_ARN")
# AUTO_APPROVE defaults to 1; set AUTO_APPROVE=0 for interactive apply.
if [[ "${AUTO_APPROVE:-1}" != "0" ]]; then
  terraform apply -auto-approve "${EXTRA[@]}"
else
  terraform apply "${EXTRA[@]}"
fi

echo
echo "Optional: scripts/apply-step-05-force-deployment.sh if tasks need a fresh pull."
