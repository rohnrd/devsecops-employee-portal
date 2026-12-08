# Complete source repository tree

Generated credentials, .local tools/caches, reports, target outputs, Terraform cache and .git internals are excluded.

```text
devsecops-employee-portal/
├── .github/
│   └── workflows/
│       └── ci.yml
├── backend/
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/
│   │   │   │   └── com/
│   │   │   │       └── devsecops/
│   │   │   │           └── portal/
│   │   │   │               ├── ApplicationInfoController.java
│   │   │   │               ├── DashboardController.java
│   │   │   │               ├── DuplicateEmailException.java
│   │   │   │               ├── Employee.java
│   │   │   │               ├── EmployeeController.java
│   │   │   │               ├── EmployeeDTO.java
│   │   │   │               ├── EmployeePortalApplication.java
│   │   │   │               ├── EmployeeRepository.java
│   │   │   │               ├── EmployeeService.java
│   │   │   │               ├── GlobalExceptionHandler.java
│   │   │   │               ├── PageResponse.java
│   │   │   │               ├── ResourceNotFoundException.java
│   │   │   │               └── SecurityHeaders.java
│   │   │   └── resources/
│   │   │       ├── db/
│   │   │       │   ├── demo/
│   │   │       │   │   └── V2__synthetic_demo.sql
│   │   │       │   └── migration/
│   │   │       │       └── V1__employees.sql
│   │   │       ├── application-demo.yml
│   │   │       └── application.yml
│   │   └── test/
│   │       └── java/
│   │           └── com/
│   │               └── devsecops/
│   │                   └── portal/
│   │                       ├── EmployeeControllerTest.java
│   │                       ├── EmployeeServiceTest.java
│   │                       └── PortalIntegrationTest.java
│   └── pom.xml
├── database/
│   ├── backup/
│   │   └── .gitkeep
│   └── init.sql
├── docker/
│   └── Dockerfile
├── docs/
│   ├── adr/
│   │   └── 0001-local-lab-boundaries.md
│   ├── comics/
│   │   ├── 00-devsecops-city-overview.png
│   │   ├── 01-part-a-architecture-blueprint.png
│   │   ├── 02-part-b-implementation-roadmap.png
│   │   ├── 03-part-c-application-components.png
│   │   ├── 04-part-d-terraform-platform-bootstrap.png
│   │   ├── 05-part-e-ci-cd-and-gitops.png
│   │   ├── 06-part-f-monitoring-and-security.png
│   │   ├── 07-part-g-validation-and-recovery.png
│   │   ├── COMIC_IMPLEMENTATION_MAPPING.md
│   │   └── README.md
│   ├── diagrams/
│   │   ├── 01-overall-architecture.mmd
│   │   ├── 01-overall-architecture.svg
│   │   ├── 02-physical-infrastructure.mmd
│   │   ├── 02-physical-infrastructure.svg
│   │   ├── 03-application-architecture.mmd
│   │   ├── 03-application-architecture.svg
│   │   ├── 04-java-component-flow.mmd
│   │   ├── 04-java-component-flow.svg
│   │   ├── 05-database-architecture.mmd
│   │   ├── 05-database-architecture.svg
│   │   ├── 06-ci-pipeline.mmd
│   │   ├── 06-ci-pipeline.svg
│   │   ├── 07-gitops-cd-pipeline.mmd
│   │   ├── 07-gitops-cd-pipeline.svg
│   │   ├── 08-terraform-ownership.mmd
│   │   ├── 08-terraform-ownership.svg
│   │   ├── 09-vault-secrets-flow.mmd
│   │   ├── 09-vault-secrets-flow.svg
│   │   ├── 10-monitoring-architecture.mmd
│   │   ├── 10-monitoring-architecture.svg
│   │   ├── 11-security-architecture.mmd
│   │   ├── 11-security-architecture.svg
│   │   ├── 12-self-healing.mmd
│   │   ├── 12-self-healing.svg
│   │   ├── 13-rollback-recovery.mmd
│   │   ├── 13-rollback-recovery.svg
│   │   ├── 14-end-to-end-validation.mmd
│   │   └── 14-end-to-end-validation.svg
│   ├── ARCHITECT_INTERVIEW_QA.md
│   ├── ARCHITECTURE.md
│   ├── ARCHITECTURE_DECISIONS.md
│   ├── ARGOCD_GUIDE.md
│   ├── CI_CD_PIPELINE.md
│   ├── DISASTER_RECOVERY.md
│   ├── FINAL_VALIDATION_REPORT.md
│   ├── GITHUB_SETUP.md
│   ├── HELM_GUIDE.md
│   ├── IMPLEMENTATION_PLAN.md
│   ├── INSTALLATION_GUIDE.md
│   ├── KNOWN_LIMITATIONS.md
│   ├── LOCAL_DEVELOPMENT.md
│   ├── MINIKUBE_GUIDE.md
│   ├── MONITORING_GUIDE.md
│   ├── OPERATIONS_GUIDE.md
│   ├── REPOSITORY_TREE.md
│   ├── SECURITY_ARCHITECTURE.md
│   ├── TECHNOLOGY_STACK.md
│   ├── TERRAFORM_GUIDE.md
│   ├── TESTING_GUIDE.md
│   ├── TROUBLESHOOTING.md
│   ├── VAULT_GUIDE.md
│   └── VERSION_MATRIX.md
├── frontend/
│   ├── assets/
│   │   ├── bootstrap.min.css
│   │   └── README.md
│   ├── css/
│   │   └── app.css
│   ├── js/
│   │   └── app.js
│   └── index.html
├── gitops/
│   ├── application-values.yaml
│   └── argo-application.yaml
├── helm/
│   └── portal-chart/
│       ├── dashboards/
│       │   ├── employee-portal-application.json
│       │   ├── infrastructure-health.json
│       │   ├── jvm-performance.json
│       │   ├── kubernetes-cluster.json
│       │   ├── postgresql.json
│       │   └── vault.json
│       ├── templates/
│       │   ├── _helpers.tpl
│       │   ├── application.yaml
│       │   ├── dashboards.yaml
│       │   ├── exporter.yaml
│       │   ├── monitoring.yaml
│       │   ├── postgresql.yaml
│       │   └── vault.yaml
│       ├── Chart.yaml
│       ├── values.schema.json
│       └── values.yaml
├── infra/
│   └── terraform/
│       ├── values/
│       │   ├── argocd.yaml
│       │   ├── monitoring.yaml
│       │   ├── vault.yaml
│       │   └── vso.yaml
│       ├── .terraform.lock.hcl
│       ├── locals.tf
│       ├── main.tf
│       ├── outputs.tf
│       ├── providers.tf
│       ├── terraform.tfvars.example
│       ├── variables.tf
│       └── versions.tf
├── monitoring/
│   ├── alerts/
│   │   └── portal-rules.yaml
│   ├── dashboards/
│   │   ├── employee-portal-application.json
│   │   ├── infrastructure-health.json
│   │   ├── jvm-performance.json
│   │   ├── kubernetes-cluster.json
│   │   ├── postgresql.json
│   │   └── vault.json
│   ├── exporters/
│   │   └── README.md
│   └── alertmanager.yaml
├── scripts/
│   ├── access-dashboards.sh
│   ├── apply-infra.sh
│   ├── backup-database.sh
│   ├── bootstrap-infra.sh
│   ├── build-local.sh
│   ├── check-prereqs.sh
│   ├── cleanup-lab.sh
│   ├── collect-diagnostics.sh
│   ├── configure-monitoring.sh
│   ├── configure-vault-auth.sh
│   ├── deploy-gitops.sh
│   ├── doctor.sh
│   ├── e2e-lifecycle-test.sh
│   ├── generate-local-config.sh
│   ├── init-vault.sh
│   ├── lab-up.sh
│   ├── lib.sh
│   ├── plan-infra.sh
│   ├── render-diagrams.sh
│   ├── restore-database.sh
│   ├── rollback.sh
│   ├── run-dast-scan.sh
│   ├── run-local.sh
│   ├── run-sonar.sh
│   ├── run-trivy.sh
│   ├── setup-github-runner.sh
│   ├── setup-prereqs.sh
│   ├── start-minikube.sh
│   ├── stop-lab.sh
│   ├── test-gitops-drift.sh
│   ├── test-persistence.sh
│   ├── unseal-vault.sh
│   ├── vendor-assets.sh
│   ├── verify-health.sh
│   ├── verify-monitoring.sh
│   ├── verify-platform.sh
│   └── verify-vault.sh
├── security/
│   ├── owasp-zap-config.conf
│   └── POLICY.md
├── tests/
│   ├── e2e/
│   │   └── lifecycle.py
│   ├── integration/
│   │   ├── monitoring.py
│   │   └── persistence.py
│   ├── smoke/
│   │   ├── browser.py
│   │   ├── requirements.txt
│   │   └── static.py
│   └── README.md
├── vault/
│   ├── portal-policy.hcl
│   └── token-review-rbac.yaml
├── .dockerignore
├── .env.example
├── .gitignore
├── docker-compose.yml
├── IMPLEMENTATION_STATUS.md
├── Makefile
├── QUICKSTART.md
├── README.md
└── RUN_APPLICATION.md
```
