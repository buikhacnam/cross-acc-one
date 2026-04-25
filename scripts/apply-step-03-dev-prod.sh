#!/usr/bin/env bash
# Step 3 (README): Apply Terraform in dev, then prod (expects shared state, ECR images, and delegated Route 53 nameservers).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

if [[ "${SKIP_DNS_DELEGATION_CHECK:-0}" != "1" ]]; then
  if ! command -v dig >/dev/null 2>&1; then
    echo "Error: 'dig' is required to verify Route 53 delegation before applying dev/prod." >&2
    echo "Install it via your OS package manager, or rerun with SKIP_DNS_DELEGATION_CHECK=1 to bypass the guard." >&2
    exit 1
  fi

  cd "$ROOT/terraform/shared"
  terraform init -input=false >/dev/null

  mapfile -t EXPECTED_NAME_SERVERS < <(terraform output -json route53_zone_name_servers | sed -e 's/^\[//' -e 's/\]$//' -e 's/,/\n/g' | tr -d '"' | awk 'NF {print tolower($1)}' | sed 's/\.$//' | sort -u)

  if [[ "${#EXPECTED_NAME_SERVERS[@]}" -eq 0 ]]; then
    echo "Error: no Route 53 name servers were found in terraform/shared output route53_zone_name_servers." >&2
    exit 1
  fi

  LIVE_NAME_SERVERS=()
  SUCCESSFUL_RESOLVER=""

  read -r -a RESOLVERS <<<"${DNS_CHECK_RESOLVERS:-1.1.1.1 8.8.8.8}"

  for RESOLVER in "${RESOLVERS[@]}"; do
    mapfile -t LIVE_NAME_SERVERS < <(dig +short NS casey.click @"$RESOLVER" | awk 'NF {print tolower($1)}' | sed 's/\.$//' | sort -u)
    if [[ "${#LIVE_NAME_SERVERS[@]}" -gt 0 ]]; then
      SUCCESSFUL_RESOLVER="$RESOLVER"
      break
    fi
  done

  if [[ "${#LIVE_NAME_SERVERS[@]}" -eq 0 ]]; then
    echo "Error: public DNS did not return any NS records for casey.click from the configured resolvers." >&2
    echo "Resolvers checked:" >&2
    printf '  %s\n' "${RESOLVERS[@]}" >&2
    echo "Expected Route 53 name servers:" >&2
    printf '  %s\n' "${EXPECTED_NAME_SERVERS[@]}" >&2
    exit 1
  fi

  if [[ "$(printf '%s\n' "${EXPECTED_NAME_SERVERS[@]}")" != "$(printf '%s\n' "${LIVE_NAME_SERVERS[@]}")" ]]; then
    echo "Error: casey.click is not delegated to the expected Route 53 hosted zone yet." >&2
    echo "Resolver used:" >&2
    printf '  %s\n' "$SUCCESSFUL_RESOLVER" >&2
    echo "Expected Route 53 name servers:" >&2
    printf '  %s\n' "${EXPECTED_NAME_SERVERS[@]}" >&2
    echo "Live public DNS name servers:" >&2
    printf '  %s\n' "${LIVE_NAME_SERVERS[@]}" >&2
    echo "Update the nameservers at Namecheap and wait for propagation, or rerun with SKIP_DNS_DELEGATION_CHECK=1 to bypass." >&2
    exit 1
  fi

  echo "Verified Route 53 delegation for casey.click via resolver $SUCCESSFUL_RESOLVER."
fi

for ENV in dev prod; do
  cd "$ROOT/terraform/$ENV"
  terraform init -input=false
  # AUTO_APPROVE defaults to 1; set AUTO_APPROVE=0 for interactive apply.
  if [[ "${AUTO_APPROVE:-1}" != "0" ]]; then
    terraform apply -auto-approve
  else
    terraform apply
  fi
done

echo
echo "Next: scripts/apply-step-04-shared-policies.sh (attach ECR repository policies using execution role ARNs from dev/prod)."
