#!/usr/bin/env bash
# Destroy workload: prod account.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/terraform/prod"
terraform init -input=false
# AUTO_APPROVE defaults to 1; set AUTO_APPROVE=0 for interactive destroy.
if [[ "${AUTO_APPROVE:-1}" != "0" ]]; then
  terraform destroy -auto-approve
else
  terraform destroy
fi
