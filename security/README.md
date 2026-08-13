# Security tooling

CI combines complementary evidence: Gitleaks for exposed secrets, CodeQL for JavaScript/TypeScript data-flow analysis, npm audit and Trivy for dependencies, Trivy for filesystem/container/misconfiguration scanning, and Checkov for Terraform policy. `trivy/trivy.yaml` is the local baseline and `policies/` contains an optional Kyverno admission policy. Read `docs/security.md` before adding exceptions; do not suppress a finding only to make a workflow green.
