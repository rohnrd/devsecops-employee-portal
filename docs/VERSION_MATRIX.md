# Selected version matrix

Pins are reproducible candidates, not a claim that all versions remain maintained or have passed vulnerability gates. Official reference URLs below must be checked during release review. Strict CI blocks known HIGH/CRITICAL findings. Never upgrade blindly. Docker image architecture and digest verification remain deployment prerequisites.

| Component | Version | Official reference | Verification / compatibility |
|---|---|---|---|
|Java|21.0.8+9|[reference](https://adoptium.net/temurin/releases/)|Build/runtime pin; later security patches require review|
|Spring Boot|3.5.16|[reference](https://spring.io/blog/2026/06/25/spring-boot-3-5-16-available-now/)|POM exists; last OSS 3.5; support conflict ADR 001|
|Maven|3.9.11|[reference](https://maven.apache.org/docs/history.html)|Build pin|
|springdoc|2.8.9|[reference](https://springdoc.org/)|Boot 3 compatible family; integration not yet run|
|Bootstrap|5.3.8|[reference](https://getbootstrap.com/docs/5.3/getting-started/introduction/)|SHA384 verified by vendor script|
|PostgreSQL|17.6-bookworm|[reference](https://www.postgresql.org/docs/17/)|Pin requires current security review before deployment|
|JaCoCo|0.8.13|[reference](https://www.jacoco.org/jacoco/trunk/doc/changes.html)|Java 21 supported|
|Kubernetes|1.33.4|[reference](https://kubernetes.io/releases/)|Lab pin; review support window before deployment|
|Terraform|1.14.3|[reference](https://developer.hashicorp.com/terraform/install)|Installed locally|
|Kubernetes provider|2.38.0|[reference](https://registry.terraform.io/providers/hashicorp/kubernetes/2.38.0/docs)|Pinned|
|Helm provider|2.17.0|[reference](https://registry.terraform.io/providers/hashicorp/helm/2.17.0/docs)|v2 block syntax|
|Argo CD chart|8.3.0|[reference](https://github.com/argoproj/argo-helm/releases)|Runtime NOT RUN|
|Vault chart / server|0.30.1 / 1.20.2|[reference](https://github.com/hashicorp/vault-helm/releases)|Runtime NOT RUN|
|VSO chart|0.10.0|[reference](https://developer.hashicorp.com/vault/docs/deploy/kubernetes/vso/installation)|CRD compatibility NOT RUN|
|kube-prometheus-stack|77.5.0|[reference](https://github.com/prometheus-community/helm-charts/releases)|Includes Prometheus, Grafana and Alertmanager pins via chart|
|postgres-exporter|0.17.1|[reference](https://github.com/prometheus-community/postgres_exporter/releases)|Runtime NOT RUN|
|SonarQube Community|25.8.0.112029|[reference](https://www.sonarsource.com/products/sonarqube/downloads/historical-downloads/)|Runtime and maintenance status require review|
|Trivy|0.76.2|[reference](https://github.com/aquasecurity/trivy/releases)|Source-secret and embedded config checks completed; vulnerability/image scans unverified|
|ZAP|2.16.1|[reference](https://www.zaproxy.org/docs/docker/)|NOT RUN|
|Helm CLI|3.18.6 (CI), 4.0.4 (local)|[reference](https://helm.sh/docs/)|Local lint/render passed|

Additional verification on 2026-12-09: all four pinned platform chart versions downloaded and rendered successfully against Kubernetes 1.33.0. The actual Grafana/Prometheus/Alertmanager/exporter subchart versions are locked by kube-prometheus-stack 77.5.0; use `helm show chart kube-prometheus-stack --repo https://prometheus-community.github.io/helm-charts --version 77.5.0` for its dependency list. Minikube installer pin is 1.36.0. Offline validation tools used kubeconform 0.7.0, promtool 3.5.0, Mermaid CLI 11.12.0, PyYAML 6.0.3 and Playwright 1.57.0; downloaded binary archives were SHA256 verified. Trivy was corrected to 0.76.2 after the initial candidate 0.65.0 lacked the expected binary assets. Checkout, setup-java and upload-artifact use immutable commit references verified to resolve in the official repositories.
