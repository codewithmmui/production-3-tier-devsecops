# Security model

## Gates and triage

| Severity | Default action | Expectation |
|---|---|---|
| Critical | Block | remediate or document emergency risk acceptance before release |
| High | Block when fixed/actionable | confirm reachability/exploitability; remediate within the release window |
| Medium | Report | prioritize by exposure and control weakness |
| Low | Report | backlog or accept explicitly |

Gitleaks and CodeQL failures block. Trivy ignores unfixed package findings in the automated blocking invocation so teams do not fail on unavailable remediation, but findings remain visible and must be risk-assessed. Checkov blocks infrastructure policy violations. Scanner suppression is allowed only in the tool's central config with finding ID, evidence, owner, approval, compensating control, and an expiry date. False positives receive the same record. Security owns critical acceptance; service and platform owners jointly own remediation.

## Control layers

- Build: locked dependencies, minimal pinned base images, production-only runtime packages, SBOM, provenance, image scan, immutable SHA tag and digest evidence.
- Runtime: non-root, no privilege escalation/capabilities, RuntimeDefault seccomp, read-only root filesystem where supported, bounded resources, no service-account token, restricted namespace, NetworkPolicy.
- Identity: short-lived GitHub OIDC constrained to repository environment; workload identity per controller; least-privilege ECR push; no access keys.
- Data: parameterized SQL, validation, production-safe errors, redacted logs, RDS TLS/encryption/private networking, Secrets Manager rotation.

Cosign keyless signing can bind the GitHub workflow identity to each digest. Store signatures in ECR and verify with Kyverno or Sigstore Policy Controller against repository, workflow, and issuer claims. Roll out admission in Audit, measure false positives, then Enforce. Build provenance does not prove runtime safety; it proves where/how the artifact was created.

Report exploitable issues with GitHub private vulnerability reporting, not public issues. Rotate any exposed credential immediately, preserve audit evidence, scope impact, patch, and add a regression control.
