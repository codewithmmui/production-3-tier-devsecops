.PHONY: install test lint local-up local-down build security terraform-validate helm-validate verify
install:
	npm --prefix frontend ci && npm --prefix backend ci
test:
	npm --prefix frontend test && npm --prefix backend test
lint:
	npm --prefix frontend run lint && npm --prefix backend run lint
build:
	npm --prefix frontend run build && npm --prefix backend run build
local-up:
	docker compose up -d --build
local-down:
	docker compose down
security:
	trivy fs --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 . && gitleaks detect --config security/gitleaks/.gitleaks.toml
terraform-validate:
	terraform -chdir=terraform fmt -check -recursive && terraform -chdir=terraform init -backend=false && terraform -chdir=terraform validate
helm-validate:
	helm lint helm/three-tier-app -f helm/three-tier-app/values-dev.yaml && helm template taskops helm/three-tier-app -f helm/three-tier-app/values-prod.yaml >/dev/null
verify:
	./scripts/verify.sh
