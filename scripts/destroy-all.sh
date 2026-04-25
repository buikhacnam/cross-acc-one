#!/usr/bin/env bash
# Full teardown: dev → prod → shared (reverse of apply order, including shared Route 53).
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"

bash "$DIR/destroy-step-01-dev.sh"
bash "$DIR/destroy-step-02-prod.sh"
bash "$DIR/destroy-step-03-shared.sh"

echo "Destroy complete."
