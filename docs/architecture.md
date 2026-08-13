# Architecture decisions

## GitOps deployment ownership

**Decision:** CI produces, scans, and records immutable artifacts; Argo CD deploys desired Git state. **Reason:** cluster credentials stay out of CI and drift is reconciled. **Trade-off:** an additional controller and a short Git update delay. **Alternative:** direct `helm upgrade` from CI is simpler but couples build identity to cluster administration.

## EKS and private nodes

**Decision:** managed EKS with nodes in two private subnets. **Reason:** EKS reduces control-plane operations while private nodes have no direct inbound internet route. **Trade-off:** EKS and NAT have fixed cost and require AWS expertise. **Alternative:** ECS is cheaper operationally for this application but demonstrates fewer portable Kubernetes controls.

## PostgreSQL boundary

**Decision:** containerized PostgreSQL locally and private RDS PostgreSQL in production. **Reason:** Compose gives zero-friction development; RDS provides backups, PITR, patching, encryption, and Multi-AZ options. **Trade-off:** local/production topology differs. **Alternative:** StatefulSet PostgreSQL shifts backup, replication, storage, and upgrades to the platform team.

## Secrets and identity

**Decision:** GitHub OIDC for CI and AWS Secrets Manager plus External Secrets for workloads. **Reason:** short-lived credentials and auditable rotation avoid static keys in Git/Kubernetes. **Trade-off:** controller and IAM configuration. **Alternative:** encrypted Git secrets still leave decryption-key and rotation management.

## Availability path

ALB sends `/api` and `/health` to the backend and `/` to Nginx. Readiness removes database-disconnected API pods; liveness checks only the process to avoid restart storms during a database outage. Rolling updates use zero unavailable and one surge, while PDBs protect voluntary disruption. HPA needs the declared CPU requests and Metrics Server.
