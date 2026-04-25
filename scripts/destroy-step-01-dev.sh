#!/usr/bin/env bash
# Destroy workload: dev account first (README destroy order).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/terraform/dev"
terraform init -input=false
# AUTO_APPROVE defaults to 1; set AUTO_APPROVE=0 for interactive destroy.
if [[ "${AUTO_APPROVE:-1}" != "0" ]]; then
  terraform destroy -auto-approve
else
  terraform destroy
fi
