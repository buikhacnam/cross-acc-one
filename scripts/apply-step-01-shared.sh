#!/usr/bin/env bash
# Step 1 (README): Shared account — first terraform apply (ECR repos, Route 53 hosted zone; repository policies empty until ARNs are set).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/terraform/shared"

terraform init -input=false

# AUTO_APPROVE defaults to 1; set AUTO_APPROVE=0 for interactive apply.
if [[ "${AUTO_APPROVE:-1}" != "0" ]]; then
  terraform apply -auto-approve
else
  terraform apply
fi

echo
echo "Route 53 name servers for casey.click:"
terraform output route53_zone_name_servers
echo
echo "Update the casey.click nameservers at Namecheap to match the values above and wait for DNS delegation to propagate."
echo "Next: scripts/apply-step-02-docker-push.sh (build and push images to both ECR repos)."
