#!/usr/bin/env bash
set -euo pipefail
root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; environment="${ENVIRONMENT:-dev}"
[[ "$environment" =~ ^(dev|staging|prod)$ ]] || { echo "ERROR: invalid ENVIRONMENT" >&2; exit 2; }
expected="destroy-${environment}"; read -r -p "This destroys the ${environment} AWS stack. Type '${expected}' to continue: " confirmation
[[ "$confirmation" == "$expected" ]] || { echo "Cancelled; nothing was destroyed."; exit 1; }
command -v terraform >/dev/null || { echo "ERROR: terraform is required" >&2; exit 1; }
terraform -chdir="$root_dir/terraform" init -reconfigure -backend-config=backend.hcl
terraform -chdir="$root_dir/terraform" destroy -var-file="environments/${environment}/terraform.tfvars"
