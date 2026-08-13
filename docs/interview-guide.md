# Interview guide

Lead with the delivery boundary: CI proves an immutable artifact; Git records desired state; Argo CD deploys it; verification proves user-visible behavior. Then trace one request and one failure.

**Why EKS?** Managed Kubernetes provides portable APIs, ecosystem controllers, policy, and workload primitives while AWS operates the control plane. The trade-off is cost/complexity; ECS would suit a smaller single-team service.

**Why private subnets?** Workers do not need unsolicited internet ingress. They egress through NAT or endpoints, while ALB is the controlled public edge. This reduces exposure but adds NAT cost and routing complexity.

**Why GitOps/Argo CD instead of CI deployment?** Pull reconciliation, drift correction, audit history, and cluster credentials remain inside the cluster. CI only needs artifact and Git permissions. The trade-off is eventual delivery and another controller.

**Why GitHub OIDC?** It exchanges a short-lived workflow identity for AWS credentials and removes permanent access keys. Trust is constrained to repository and protected environment; permissions are separate and least-privilege.

**Why immutable SHA tags and digests?** A release cannot silently change underneath the deployment. SHA connects source to image; digest proves exact bytes. SBOM, provenance, and future Cosign signing add evidence and enforceable identity.

**Readiness vs liveness?** Readiness includes database connectivity and controls traffic. Liveness only proves the process responds, preventing database outages from causing restart storms. Startup gives slow initialization a bounded window.

**How is rollback verified?** Undo alone is not success. The script requires completed rollout, desired=available replicas, Ready/non-crashing pods, live/ready responses, frontend reachability when provided, a POST→GET→DELETE test, and operational observation. GitOps also requires reverting desired state.

**How are secrets protected?** Local `.env` is ignored. Production values stay in Secrets Manager; External Secrets uses workload identity. Logs redact sensitive fields, GitHub uses OIDC, and Terraform state is encrypted/restricted. Rotation and recovery are tested.

**How does HPA work?** It compares observed CPU usage to CPU requests and changes replicas within bounds. Therefore realistic requests and Metrics Server are mandatory; stabilization avoids flapping. HPA cannot fix a database bottleneck.

**What happens when a pod dies?** The ReplicaSet replaces it; Services exclude it through readiness; remaining replicas and PDB preserve availability. Alerts expose repeated restarts rather than hiding them behind self-healing.

**How would you reduce cost?** Right-size, use Graviton/Spot tolerant pools, autoscale, expire ECR/logs, stop demo stacks, add VPC endpoints only when their fixed cost wins, and consider ECS. One demo NAT is cheaper but less resilient.

**How would you scale to millions of requests?** Load test, define capacity/SLOs, cache static/API reads, tune pooling and indexes, separate read/write paths, add replicas/partitioning/queues, use CDN/WAF, and remove hot labels/logs. Scale from measured bottlenecks, not architecture fashion.

**How improve DR or multi-region?** Validate RTO/RPO, cross-region copy ECR/backups, provision secondary infrastructure, replicate data with explicit consistency/failover ownership, Route 53 health routing, and rehearse failback. Multi-region application compute is easy; safe database writes are the hard part.

**How debug a failed deployment?** Establish impact and change, inspect Argo diff/sync, Deployment conditions/events, pod state/previous logs, probes, endpoints, policies, secrets metadata, image existence/digest, and saturation. Fix or revert, then run the functional verifier and watch SLOs.
