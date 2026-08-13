# Monitoring and alert runbooks

Demo SLIs are availability = non-5xx valid requests / valid requests and latency = proportion of valid API requests below 500 ms. Demo SLOs are 99.9% availability and 95% below 500 ms over 30 days; exclude explicitly invalid client requests, health probes, and metrics traffic in a production recording rule. These objectives are portfolio assumptions and require adjustment from workload and user-impact data.

Prometheus scrapes bounded `method`, normalized `route`, and `status_code` labels. IDs, raw paths, request IDs, and user values never become metric labels. Loki ingests JSON stdout and labels only stable fields such as namespace, service, environment, and level; query the parsed `request_id` field for correlation rather than indexing it as a label. Configure retention/object storage to compliance and cost needs.

## HighErrorRate

Meaning: 5xx responses exceed 5% for 10 minutes. Causes: database outage, bad release, saturation, dependency failure. Investigate `kubectl logs -n taskops deploy/taskops-three-tier-app-backend --since=15m`, readiness, database failure metrics, recent Argo sync, and p95. Remediate by rollback, restoring connectivity/capacity, or failing over the database. Page the service owner; escalate to platform/database on-call after 10 minutes or immediately for broad impact.

## HighLatency

Meaning: p95 exceeds 500 ms for 15 minutes. Check request rate, CPU throttling, pool wait/database queries, node saturation, and release change. Scale only after identifying saturation; optimize/rollback slow queries or releases. Escalate if the latency SLO burn continues for 30 minutes.

## DeploymentUnavailable

Meaning: required replicas remain unavailable for 10 minutes. Check `kubectl describe deployment`, events, pending pods, PDB, image pulls, and probes. Correct image/config/capacity or revert GitOps. Page platform and application owners.

## PodRestartingFrequently

Meaning: more than three restarts in 15 minutes. Use `kubectl logs POD --previous`, inspect exit reason/OOMKilled and probes, then correct limits, configuration, or code. Escalate immediately when multiple replicas restart.

## HighCPU

Meaning: sustained CPU above 90% of limit for 20 minutes, not a brief spike. Inspect throttling and traffic, validate HPA/requests, profile, then scale or optimize. Escalate when capacity cannot maintain the latency SLO.
