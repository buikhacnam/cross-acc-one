#!/usr/bin/env bash
# Run the automated apply steps around the manual DNS delegation pause. After Namecheap nameservers are updated and propagated, rerun step 3 onward.
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"

bash "$DIR/apply-step-01-shared.sh"
bash "$DIR/apply-step-02-docker-push.sh"

cat <<'EOF'

Manual step required before continuing:
1. Update the casey.click nameservers at Namecheap to the Route 53 values printed by apply-step-01-shared.sh.
2. Wait for DNS delegation to propagate.
3. Run:
   scripts/apply-step-03-dev-prod.sh
   scripts/apply-step-04-shared-policies.sh

apply-step-03-dev-prod.sh now checks public NS delegation for casey.click before applying dev/prod.
If tasks were already failing after policies are in place, run: scripts/apply-step-05-force-deployment.sh
EOF
