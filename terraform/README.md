# Terraform

The root configuration composes VPC, EKS, ECR, and IAM modules. Initialize with `terraform init -backend-config=backend.hcl` and plan with `terraform plan -var-file=environments/dev/terraform.tfvars`.

Bootstrap the versioned, encrypted S3 bucket once outside this state, enable bucket public-access blocking, then copy `backend.hcl.example` to the ignored `backend.hcl`. Terraform's S3 `use_lockfile` locking is used; grant CI `s3:GetObject`, `PutObject`, `DeleteObject`, and `ListBucket` only for the state prefix and `.tflock`. State is sensitive and never committed.

One NAT Gateway keeps the demo affordable but is an AZ dependency. Production should use one NAT per AZ. EKS nodes are private; the public control-plane endpoint should be restricted by CIDR or made private after a private runner is available. Add-ons needing AWS permissions should use EKS Pod Identity or IRSA with dedicated roles. The included OIDC role is deliberately ECR-only; cluster deployment is performed by Argo CD.
