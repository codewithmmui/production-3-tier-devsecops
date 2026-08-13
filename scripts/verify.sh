#!/usr/bin/env bash
set -euo pipefail
namespace="${NAMESPACE:-taskops}"; release="${RELEASE:-taskops}"; timeout="${VERIFY_TIMEOUT:-180s}"; failures=()
command -v kubectl >/dev/null || { echo "ERROR: kubectl is required" >&2; exit 1; }
check(){ local name="$1"; shift; if "$@"; then echo "PASS: $name"; else echo "FAIL: $name" >&2; failures+=("$name"); fi; }
for component in frontend backend; do check "$component rollout" kubectl -n "$namespace" rollout status "deployment/${release}-three-tier-app-${component}" --timeout="$timeout"; done
for component in frontend backend; do
  deployment="${release}-three-tier-app-${component}"
  desired="$(kubectl -n "$namespace" get deployment "$deployment" -o jsonpath='{.spec.replicas}' 2>/dev/null || echo 0)"
  available="$(kubectl -n "$namespace" get deployment "$deployment" -o jsonpath='{.status.availableReplicas}' 2>/dev/null || echo 0)"
  [[ "$desired" =~ ^[0-9]+$ && "$desired" -gt 0 && "$desired" == "$available" ]] || failures+=("$component desired replicas ($desired) != available replicas ($available)")
done
not_ready="$(kubectl -n "$namespace" get pods --no-headers 2>/dev/null | awk '$2 !~ /^[0-9]+\/[0-9]+$/ || $3 != "Running" {print}' || true)"
[[ -z "$not_ready" ]] || failures+=("pods are not Ready/Running: $not_ready")
crashing="$(kubectl -n "$namespace" get pods -o jsonpath='{range .items[*]}{.metadata.name}{" "}{range .status.containerStatuses[*]}{.state.waiting.reason}{" "}{end}{"\n"}{end}' | grep -E 'CrashLoopBackOff|ImagePullBackOff|ErrImagePull' || true)"
[[ -z "$crashing" ]] || failures+=("pods are crash-looping or cannot pull: $crashing")
backend_url="${BACKEND_URL:-}"; frontend_url="${FRONTEND_URL:-}"; pf_pid=""
cleanup(){ [[ -z "$pf_pid" ]] || kill "$pf_pid" 2>/dev/null || true; }; trap cleanup EXIT
if [[ -z "$backend_url" ]]; then kubectl -n "$namespace" port-forward "service/${release}-three-tier-app-backend" 18080:3000 >/tmp/taskops-verify-portforward.log 2>&1 & pf_pid=$!; sleep 2; backend_url=http://127.0.0.1:18080; fi
check "backend liveness" curl --fail --silent --show-error "$backend_url/health/live"
check "backend readiness" curl --fail --silent --show-error "$backend_url/health/ready"
if [[ -n "$frontend_url" ]]; then check "frontend reachability" curl --fail --silent --show-error "$frontend_url/"; else echo "SKIP: frontend reachability (set FRONTEND_URL for external validation)"; fi
payload='{"title":"deployment-smoke-test","description":"created by verify.sh","priority":"low","status":"todo","due_date":null}'
created="$(curl --fail --silent --show-error -H 'Content-Type: application/json' -d "$payload" "$backend_url/api/tasks" 2>/dev/null || true)"
task_id="$(printf '%s' "$created" | sed -n 's/.*"id":"\([^"]*\)".*/\1/p')"
if [[ -n "$task_id" ]] && curl --fail --silent "$backend_url/api/tasks/$task_id" | grep -q deployment-smoke-test; then echo "PASS: create/read API smoke test"; curl --fail --silent -X DELETE "$backend_url/api/tasks/$task_id" >/dev/null || failures+=("smoke-test cleanup"); else failures+=("create/read API smoke test"); fi
if [[ -n "${PROMETHEUS_URL:-}" ]]; then echo "INFO: validate the HighErrorRate rule in Prometheus at $PROMETHEUS_URL"; else echo "SKIP: post-deploy error rate (set PROMETHEUS_URL)"; fi
if ((${#failures[@]})); then printf 'VERIFICATION FAILED:\n - %s\n' "${failures[@]}" >&2; exit 1; fi
echo "Verification succeeded."
