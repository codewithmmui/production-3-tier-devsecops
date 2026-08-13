# Troubleshooting and controlled failure lab

Start with user impact and the most recent change, preserve evidence, then narrow from ingress → service/endpoints → pod/probe → application → database. Useful commands:

```bash
kubectl get pods -A
kubectl describe pod <pod> -n taskops
kubectl logs <pod> -n taskops
kubectl logs <pod> -n taskops --previous
kubectl get events -A --sort-by=.metadata.creationTimestamp
kubectl get svc,ingress,endpoints -n taskops
kubectl rollout status deployment/<name> -n taskops
kubectl top pods -n taskops
kubectl top nodes
argocd app get taskops-production
argocd app diff taskops-production
docker compose ps
docker compose logs backend postgres
terraform state list
terraform plan -refresh-only -var-file=environments/dev/terraform.tfvars
aws eks describe-cluster --name <cluster> --region us-east-1
aws ecr describe-images --repository-name <repository>
```

Never paste secrets from `kubectl describe`, Terraform state, or CI logs into an incident channel. Avoid `terraform state` mutation until state is backed up and the cause is understood.

## Failure scenarios

Run only in a disposable namespace and revert each change before the next.

### Wrong Service selector

**Symptoms/evidence:** ALB/API 503; Service exists but `kubectl get endpoints` is empty. **Diagnosis/root cause:** compare Service selector to pod labels; the selector was deliberately changed. **Commands:** `kubectl get svc,endpoints,pods --show-labels -n taskops`. **Remediation:** restore the chart selector and sync Argo. **Verification:** endpoints contain every Ready pod and the functional smoke test passes.

### Wrong readiness port

**Symptoms/evidence:** pods Running but 0/1 Ready; describe shows connection refused on probe. **Diagnosis/root cause:** readiness targets a port not exposed by the container. **Commands:** `kubectl describe pod`, `kubectl exec ... -- wget -qO- localhost:3000/health/ready`. **Remediation:** restore named `http`/3000 port. **Verification:** rollout and `/health/ready` pass.

### Invalid database credentials

**Symptoms/evidence:** readiness 503, DB failure metric rises, PostgreSQL authentication error appears without the password. **Diagnosis/root cause:** compare secret version metadata and application rollout time; never print the value. **Commands:** `kubectl get externalsecret`, `kubectl describe externalsecret`, sanitized backend logs. **Remediation:** correct Secrets Manager, force refresh/rotation, restart only if needed. **Verification:** readiness and CRUD smoke test pass.

### Missing image

**Symptoms/evidence:** `ImagePullBackOff`/`ErrImagePull`; events report manifest unknown. **Diagnosis/root cause:** immutable tag was never pushed or repository/IAM is wrong. **Commands:** `kubectl describe pod`, `aws ecr describe-images`. **Remediation:** select an existing signed/scanned digest or rebuild through CI; revert GitOps. **Verification:** image ID matches evidence and rollout passes.

### CPU constraint

**Symptoms/evidence:** latency alert, throttling, HPA at maximum. **Diagnosis/root cause:** intentionally tiny limit or load beyond capacity. **Commands:** `kubectl top pods`, inspect HPA and `container_cpu_cfs_throttled_seconds_total`. **Remediation:** restore measured request/limit, scale safely, remove test traffic. **Verification:** p95 and saturation recover for an observation window.

### NetworkPolicy blocks backend

**Symptoms/evidence:** frontend/API or database connection timeouts while pods are healthy locally. **Diagnosis/root cause:** deny policy lacks correct pod/namespace/CIDR allowance or DNS. **Commands:** inspect policies, run a temporary restricted diagnostic pod, query CoreDNS logs. **Remediation:** add only the required source/destination/port and preserve UDP/TCP 53. **Verification:** intended flow works and an unrelated pod remains blocked.

### Broken environment variable

**Symptoms/evidence:** startup exit with environment validation message or incorrect CORS behavior. **Diagnosis/root cause:** malformed ConfigMap value or missing secret key. **Commands:** inspect ConfigMap keys and ExternalSecret status without printing secret data; `kubectl logs --previous`. **Remediation:** correct Git values/source secret and sync. **Verification:** new revision becomes Ready and browser/API smoke tests pass.

## Safe chaos lab

In a demo namespace, record a baseline and watch SLO panels. Delete one application pod (`kubectl delete pod <pod>`), scale backend 2→4→2, or temporarily apply a namespaced deny policy. Confirm replacement, PDB/readiness behavior, alert timing, and recovery; remove the experiment and run `scripts/verify.sh`. Resource-pressure tests must use a dedicated pod with strict limits. Never target kube-system, databases, nodes, cloud networking, or production; define owner, abort condition, duration, and cleanup before starting.
