#!/usr/bin/env bash
set -euo pipefail
root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; namespace="${NAMESPACE:-taskops}"; release="${RELEASE:-taskops}"
command -v kubectl >/dev/null || { echo "ERROR: kubectl is required" >&2; exit 1; }
for component in frontend backend; do kubectl -n "$namespace" rollout undo "deployment/${release}-three-tier-app-${component}"; done
echo "Rollback submitted; objective verification now begins."
NAMESPACE="$namespace" RELEASE="$release" "$root_dir/scripts/verify.sh" || { echo "ERROR: rollback verification failed; rollback is NOT successful" >&2; exit 1; }
echo "Rollback verified successfully."
