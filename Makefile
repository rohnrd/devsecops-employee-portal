SHELL := /bin/bash
.DEFAULT_GOAL := help
.PHONY: help check setup configure test local-up local-down build helm terraform plan apply bootstrap deploy vault-init vault-unseal vault-config monitor-config e2e drift backup restore rollback dashboards stop clean audit
help:
	@echo "check setup configure test build local-up local-down cluster-up infra-plan infra-apply vault-init vault-unseal vault-configure vault-verify monitor-config gitops-deploy verify dashboards sonar trivy dast e2e drift-test persistence-test backup restore rollback diagnostics doctor lab-up stop cleanup audit"
check:
	@scripts/check-prereqs.sh
setup:
	@scripts/setup-prereqs.sh
configure:
	@scripts/generate-local-config.sh
build test:
	@scripts/build-local.sh
local-up:
	@scripts/run-local.sh
local-down:
	docker compose down
helm:
	helm lint helm/portal-chart --set image.requireDigest=false
	helm template employee-portal helm/portal-chart --namespace portal --set image.requireDigest=false > /tmp/portal-rendered.yaml
terraform:
	terraform -chdir=infra/terraform init -backend=false
	terraform -chdir=infra/terraform validate
plan:
	@scripts/plan-infra.sh
apply:
	@scripts/apply-infra.sh
bootstrap:
	@scripts/bootstrap-infra.sh
deploy:
	@scripts/deploy-gitops.sh
vault-init:
	@scripts/init-vault.sh
vault-unseal:
	@scripts/unseal-vault.sh
vault-config:
	@scripts/configure-vault-auth.sh
monitor-config:
	@scripts/configure-monitoring.sh
e2e:
	@scripts/e2e-lifecycle-test.sh
drift:
	@scripts/test-gitops-drift.sh
backup:
	@scripts/backup-database.sh
restore:
	@scripts/restore-database.sh "$(FILE)"
rollback:
	@scripts/rollback.sh "$(DIGEST)"
dashboards:
	@scripts/access-dashboards.sh
stop:
	@scripts/stop-lab.sh
clean:
	@scripts/cleanup-lab.sh
audit:
	python3 tests/smoke/static.py
	node --check frontend/js/app.js
	@for f in scripts/*.sh; do bash -n "$$f" || exit; done

cluster-up:
	@scripts/start-minikube.sh
infra-plan: plan
infra-apply: apply
vault-configure: vault-config
vault-verify:
	@scripts/verify-vault.sh
gitops-deploy: deploy
verify:
	@scripts/verify-platform.sh
sonar:
	@scripts/run-sonar.sh
trivy:
	@scripts/run-trivy.sh "$(IMAGE)"
dast:
	@scripts/run-dast-scan.sh baseline
drift-test: drift
diagnostics:
	@scripts/collect-diagnostics.sh
cleanup: clean
doctor:
	@scripts/doctor.sh
lab-up:
	@scripts/lab-up.sh
persistence-test:
	@scripts/test-persistence.sh
verify-monitoring:
	@scripts/verify-monitoring.sh
