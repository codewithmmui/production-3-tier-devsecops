# Production 3-Tier DevSecOps Platform on AWS EKS

**A production-style DevSecOps implementation using Terraform, Docker, Kubernetes, GitHub Actions, Argo CD, AWS EKS, Trivy, Prometheus, Grafana and Loki.**

[![PR Checks](https://github.com/codewithmmui/production-3-tier-devsecops/actions/workflows/pr-checks.yml/badge.svg)](https://github.com/codewithmmui/production-3-tier-devsecops/actions/workflows/pr-checks.yml) [![Security](https://github.com/codewithmmui/production-3-tier-devsecops/actions/workflows/security.yml/badge.svg)](https://github.com/codewithmmui/production-3-tier-devsecops/actions/workflows/security.yml) [![Terraform](https://github.com/codewithmmui/production-3-tier-devsecops/actions/workflows/terraform.yml/badge.svg)](https://github.com/codewithmmui/production-3-tier-devsecops/actions/workflows/terraform.yml)

## Overview

TaskOps is a working React/TypeScript, Express, and PostgreSQL task manager wrapped in an enterprise delivery path: pull-request quality and security gates, immutable images in ECR, declarative Argo CD delivery to private-node EKS, and metrics/logs/alerts with objective deployment and rollback verification. The application supports CRUD, completion, priorities, due dates, search, and filters.

```mermaid
flowchart LR
  Dev[Developer] --> GitHub --> CI[GitHub Actions] --> Security[Security gates]
  Security --> ECR[Amazon ECR] --> GitOps[Immutable GitOps update] --> Argo[Argo CD] --> EKS[Amazon EKS]
  Users --> ALB[AWS ALB] --> FE[React + Nginx] --> API[Express API] --> DB[(PostgreSQL / RDS)]
  EKS --> Prom[Prometheus] --> Grafana
  EKS --> Loki --> Grafana
```

## Engineering highlights

- API: Zod validation, parameterized SQL, pooling, JSON logs/request IDs, bounded bodies, rate limiting, safe errors, security headers, CORS, graceful signals, liveness/readiness, and bounded-label Prometheus metrics.
- Runtime: deterministic multi-stage builds, pinned bases, non-root users, read-only-compatible workloads, probes, requests/limits, HPA, PDB, rolling updates, Pod Security labels, and NetworkPolicy.
- Supply chain: CodeQL, Gitleaks, Trivy, Checkov, dependency audit, CycloneDX SBOMs, BuildKit provenance, immutable SHA tags, and recorded digests. Cosign keyless signing is the next enforcement step.
- Platform: reusable VPC/EKS/ECR/IAM Terraform, S3 lockfiles, private workers, managed add-ons, EKS OIDC, GitHub OIDC scoped to a protected environment, External Secrets, ALB, and optional ExternalDNS.
- SRE: 99.9% demo availability and p95 <500 ms objectives, dashboards, sustained alerts, verified rollout, functional smoke test, and rollback that fails closed.

## Technology and repository

| Area | Technology | Location |
|---|---|---|
| Application | React 19, TypeScript, Vite; Node 22, Express; PostgreSQL 16 | `frontend/`, `backend/`, `database/` |
| Local runtime | Docker Compose, Nginx | `docker-compose.yml` |
| Cloud | AWS VPC, EKS, ECR, IAM/OIDC | `terraform/` |
| Workloads | Helm, Kubernetes, Kustomize, Argo CD | `helm/`, `kubernetes/`, `argocd/` |
| Security | Trivy, Gitleaks, CodeQL, Checkov, Kyverno example | `security/`, `.github/workflows/` |
| Operations | Prometheus, Grafana, Loki, Alertmanager | `monitoring/`, `scripts/` |

## Run locally

Prerequisites: Docker Engine with Compose v2 and approximately 2 GB free memory.

```bash
cp .env.example .env
docker compose up -d --build
docker compose ps
```

Open the UI at <http://localhost:8080>. API: <http://localhost:3000/api/tasks>; liveness: <http://localhost:3000/health/live>; readiness: <http://localhost:3000/health/ready>; metrics: <http://localhost:3000/metrics>. The example password is local-only. PostgreSQL is isolated from the host and the public Compose network.

Run without containers for checks: `make install lint test build`. Reset local data with `docker compose down -v` only when intentional.

## Delivery path

PRs run both application pipelines, CodeQL SAST, Gitleaks, dependency and Trivy scans, Terraform format/validate/Checkov, and Helm lint/render; PRs cannot deploy. A protected `main` release assumes an AWS role using GitHub OIDC, builds SHA-tagged images with provenance, blocks actionable high/critical image findings, emits CycloneDX SBOMs/digests, pushes ECR, and updates GitOps values. Argo CD owns deployment, drift correction, pruning, and health. This separation keeps CI credentials out of the cluster and preserves Git as deployment evidence.

Recommended branch protection: require PRs, `application`, `security`, and `infrastructure` checks, resolved reviews and CODEOWNER approval; block direct/force pushes and deletion. Use `feature/* → PR → main`; promote environment-specific values with protected GitHub Environments rather than long-lived GitFlow branches.

## AWS deployment

1. Create a versioned, encrypted, public-blocked S3 state bucket; copy `terraform/backend.hcl.example` to ignored `terraform/backend.hcl` and update it.
2. Set repository/org variables in a tfvars file, run `terraform init -backend-config=backend.hcl`, `terraform plan -var-file=environments/dev/terraform.tfvars`, review cost/security, then explicitly apply.
3. Run `aws eks update-kubeconfig --region us-east-1 --name production-3-tier-devsecops-dev`.
4. Install AWS Load Balancer Controller, Metrics Server, EBS CSI dependencies, External Secrets Operator, Prometheus stack, Loki, and Argo CD using their maintained Helm charts and dedicated Pod Identity/IRSA roles.
5. Put the RDS secret JSON in Secrets Manager, configure the `ClusterSecretStore`, and set RDS endpoint/CORS/host/certificate values.
6. Configure `AWS_DEPLOY_ROLE_ARN`, `AWS_TERRAFORM_ROLE_ARN`, and protected GitHub environments. Push images or let Release do it, apply the Argo project/application, then run `BACKEND_URL=https://... FRONTEND_URL=https://... ./scripts/verify.sh`.

Terraform never applies from PRs, and the workflow intentionally leaves production apply behind manual Environment approval. See [deployment](docs/deployment.md) and [Terraform notes](terraform/README.md).

## Kubernetes, secrets, and HTTPS

Helm is the canonical deployment; Kustomize bases show a lower-level alternative. Production uses an internet-facing ALB with ACM and optionally ExternalDNS: Route 53 → ACM TLS → ALB → EKS. Domain and certificate ARN are values, never hardcoded. External Secrets maps only the database password from AWS Secrets Manager; other non-secret database settings stay in ConfigMap. Production should use private, encrypted RDS PostgreSQL with TLS, automated backups/PITR, Multi-AZ as needed, credential rotation, and restore drills—not an in-cluster database.

NetworkPolicy defaults to deny. ALB/controller ingress must be adapted to the chosen CNI/security-group mode; frontend reaches backend, backend reaches PostgreSQL, and both retain TCP/UDP DNS access to kube-system. Validate policy in staging before enforcing it.

## Security policy

Critical vulnerabilities block. High findings block when fixed/actionable and are triaged for exploitability; medium/low report and enter backlog by risk. Exceptions require evidence, named owner, compensating controls, approval, and expiry. Secrets, state, private keys, authorization headers, and mutable `latest` production tags are prohibited. See [security](docs/security.md).

## Observability and SRE

Prometheus scrapes `/metrics`; dashboards cover request rate, error rate, p50/p95/p99, availability, CPU/memory, replicas/restarts, nodes, saturation, and health. Loki stores structured container logs; `request_id` is parsed for correlation but should not be a Loki label because it is high-cardinality. Alerts wait through transient spikes and link to runbooks. Demo objectives are 99.9% valid-request availability and 95% of API requests under 500 ms; tune using real traffic and an error budget. See [monitoring](docs/monitoring.md).

## Rollback and recovery

`scripts/rollback.sh` undoes both deployments, then invokes the same objective verifier used after deploy: rollout, desired/available replicas, Ready pods, crash/image state, live/ready endpoints, frontend reachability when supplied, and a POST→GET→DELETE API test. A zero exit from `rollout undo` is never sufficient. GitOps users should normally revert the bad image commit so Argo CD does not re-apply it. See [disaster recovery](docs/disaster-recovery.md).

## Cost and trade-offs

The demo defaults to a single NAT Gateway and small node group to limit cost; that sacrifices AZ-level NAT resilience. Production should consider NAT-per-AZ, VPC endpoints, Graviton, right-sizing, Cluster Autoscaler/Karpenter, Spot for tolerant pools, ECR lifecycle, log retention, and AWS Budgets. Destroy unused demo stacks with `ENVIRONMENT=dev ./scripts/destroy.sh`; it requires typing an environment-specific confirmation. EKS, NAT Gateway, ALB, and observability storage incur charges even at low traffic.

## Documentation

- [Architecture decisions](docs/architecture.md) · [Deployment](docs/deployment.md) · [Security](docs/security.md) · [Monitoring](docs/monitoring.md)
- [Troubleshooting and failure lab](docs/troubleshooting.md) · [Disaster recovery](docs/disaster-recovery.md) · [Interview guide](docs/interview-guide.md)

## Screenshots

Real screenshots are intentionally not fabricated. Replace these placeholders after deploying: application UI, GitHub Actions, EKS workloads, Argo CD application, Grafana dashboards, Trivy results, and Terraform plan. Store sanitized images under `docs/images/`; never expose account IDs, endpoints, secrets, or customer data.

## Future improvements

Add RDS and controller modules behind flags, keyless Cosign signing plus admission verification, OpenTelemetry traces, canary delivery with Argo Rollouts, WAF, private API endpoint/runners, multi-account promotion, and multi-region database/DNS failover after validating business RTO/RPO.

For concise interview talking points, start with [docs/interview-guide.md](docs/interview-guide.md).
