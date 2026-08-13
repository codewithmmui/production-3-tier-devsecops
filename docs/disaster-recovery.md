# Disaster recovery runbook

Portfolio assumptions: **RTO 4 hours** and **RPO 15 minutes** for production. These are illustrative, not contractual; validate them through restore drills and business-impact analysis.

Git is the desired-state source for application, infrastructure, and platform configuration. Terraform can recreate VPC/EKS/ECR/IAM in a clean account/region from reviewed state; ECR immutable images and CI SBOM/digest evidence recover exact releases. Mirror critical images or retain build inputs if regional ECR loss is in scope.

Production RDS should use encryption, private subnets, TLS verification, automated backups with PITR, deletion protection, credential rotation, and optionally Multi-AZ/cross-region snapshot copies. A backup is not evidence of recovery: restore quarterly into an isolated network, run schema checks and CRUD tests, measure recovery, then securely delete the drill environment.

## Recovery sequence

1. Declare incident, freeze changes, choose recovery point, and preserve audit evidence.
2. Verify Terraform state integrity/version; if unavailable, recover a versioned S3 object rather than importing blindly.
3. Recreate infrastructure, configure EKS access, then controllers/CRDs before applications.
4. Restore RDS snapshot/PITR to private subnets; validate encryption/TLS and schema consistency.
5. Restore Secrets Manager values through an approved break-glass process and rotate compromised credentials. External Secrets repopulates Kubernetes secrets.
6. Apply Argo project/application; verify deployed image digests against ECR/release evidence.
7. Restore Route 53 only after ALB health and end-to-end smoke tests pass. Lower TTL ahead of planned recovery tests.
8. Run `scripts/verify.sh`, inspect SLOs/error rate for 30 minutes, communicate recovery, and document actual RTO/RPO.

For regional failover, pre-provision or regularly test the secondary region, replicate database backups/images, keep regional ACM certificates, and use Route 53 health/failover records. Avoid claiming active-active until data consistency, write ownership, secrets, observability, capacity, and failback have all been exercised.
