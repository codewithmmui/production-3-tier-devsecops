# Contributing

Create a focused `feature/*` branch, add tests, and open a pull request. Commits should be small and explain intent. PRs require application tests, security gates, Terraform validation, and Helm rendering. Never include credentials, state, generated dependencies, or mutable production image tags.

For infrastructure changes, include plan evidence, cost impact, blast radius, and rollback steps. Security exceptions require an owner, evidence that the finding is not exploitable or an explicit risk acceptance, compensating controls, and an expiry date.
