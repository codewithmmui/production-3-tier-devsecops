# Deployment guide

## Prerequisites and state

Use Terraform >=1.10, AWS CLI v2, kubectl, Helm 3, Docker, an AWS account, and a reviewed cost budget. Bootstrap the S3 backend described in `terraform/README.md`. Keep separate state keys and preferably separate AWS accounts for dev/staging/prod. Never put backend credentials in the HCL file.

```bash
cd terraform
cp backend.hcl.example backend.hcl
terraform fmt -check -recursive
terraform init -backend-config=backend.hcl
terraform validate
terraform plan -var-file=environments/dev/terraform.tfvars -out=tfplan
terraform show tfplan
terraform apply tfplan
aws eks update-kubeconfig --region us-east-1 --name production-3-tier-devsecops-dev
```

Install controllers from maintained upstream charts: Metrics Server, AWS Load Balancer Controller, External Secrets, Argo CD, kube-prometheus-stack, and Loki. Give each AWS-integrated controller a dedicated EKS Pod Identity or IRSA role; ExternalDNS should only change records in the selected hosted zone. Configure ALB controller subnet tags and security groups. Never grant wildcard Route 53 write across the account.

Create an RDS database privately, apply `database/migrations/001_create_tasks.sql` using a controlled migration job or deployment pipeline, then seed only non-production environments. Store `{ "password": "..." }` in the configured Secrets Manager path and create an External Secrets `ClusterSecretStore` using workload identity.

Set actual ECR repositories, SHA tags, host, ACM ARN, database endpoint, and CORS origin in environment values. Apply `argocd/projects/taskops.yaml` then `argocd/applications/production.yaml` after replacing repository placeholders. Argo health must become Healthy/Synced.

```bash
kubectl get deployments,pods,svc,ingress -n taskops
BACKEND_URL=https://tasks.example.com FRONTEND_URL=https://tasks.example.com ./scripts/verify.sh
```

Production promotion requires a protected GitHub Environment reviewer. If verification fails, stop promotion, inspect events/logs/metrics, revert the GitOps image commit, synchronize Argo, and run verification again. Direct rollback is an emergency mechanism and must be followed by a Git revert.

HTTPS flow is Route 53 → ACM certificate attached to ALB → target pods. Set `ingress.host` and `ingress.certificateArn`; do not hardcode them in the chart. Add ExternalDNS only after restricting its IAM policy to the intended hosted-zone ARN.
