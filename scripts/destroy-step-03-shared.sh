#!/usr/bin/env bash
# Destroy shared account resources (ECR repositories, repository policies, and the Route 53 hosted zone) after dev and prod are destroyed.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/terraform/shared"
terraform init -input=false
# AUTO_APPROVE defaults to 1; set AUTO_APPROVE=0 for interactive destroy.
if [[ "${AUTO_APPROVE:-1}" != "0" ]]; then
  terraform destroy -auto-approve
else
  terraform destroy
fi
