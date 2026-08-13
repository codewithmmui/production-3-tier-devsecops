#!/usr/bin/env bash
set -euo pipefail
root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
namespace="${NAMESPACE:-taskops}"; release="${RELEASE:-taskops}"; environment="${ENVIRONMENT:-dev}"
case "$environment" in dev|staging|prod) ;; *) echo "ERROR: ENVIRONMENT must be dev, staging, or prod" >&2; exit 2;; esac
for command in kubectl helm; do command -v "$command" >/dev/null || { echo "ERROR: $command is required" >&2; exit 1; }; done
[[ -n "${FRONTEND_IMAGE_TAG:-}" && -n "${BACKEND_IMAGE_TAG:-}" ]] || { echo "ERROR: immutable FRONTEND_IMAGE_TAG and BACKEND_IMAGE_TAG are required" >&2; exit 2; }
helm upgrade --install "$release" "$root_dir/helm/three-tier-app" --namespace "$namespace" --create-namespace --atomic --timeout 10m -f "$root_dir/helm/three-tier-app/values-${environment}.yaml" --set-string frontend.image.tag="$FRONTEND_IMAGE_TAG" --set-string backend.image.tag="$BACKEND_IMAGE_TAG"
NAMESPACE="$namespace" RELEASE="$release" "$root_dir/scripts/verify.sh"
