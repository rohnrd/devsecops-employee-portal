# Ubuntu 24.04 prerequisites

Inspect `make check` before installation; no installation was performed on the development host. Administrative approval is required before sudo commands.

```bash
sudo apt-get update
sudo apt-get install -y openjdk-21-jdk maven git curl ca-certificates openssl python3 python3-venv unzip
java -version
mvn -version
```

Install Docker Engine and Compose from https://docs.docker.com/engine/install/ubuntu/ using its signed apt repository; verify the current signing-key fingerprint. Follow post-install guidance carefully: docker group access is effectively root access. Prefer a dedicated lab VM.

Install Minikube from https://minikube.sigs.k8s.io/docs/start/, selecting arm64 or amd64; pin a release and compare its SHA-256 from the official release before installation. Install kubectl compatible with Kubernetes 1.33 from https://kubernetes.io/docs/tasks/tools/install-kubectl-linux/ and verify its published checksum. Helm 3.18.6: https://github.com/helm/helm/releases/tag/v3.18.6; Terraform 1.14.3: https://releases.hashicorp.com/terraform/1.14.3/. Verify archive checksums (and signature where provided) before moving binaries into PATH. Do not pipe downloaded scripts to sudo shell. CI container pins avoid requiring these tools on hosted runners.

Install Trivy 0.76.2 from https://github.com/aquasecurity/trivy/releases and verify its release checksums. ZAP runs in Docker. GitHub CLI (`gh`) is required only for the trusted publishing runner. Install using https://cli.github.com/manual/installation.

Sonar requires vm.max_map_count >= 524288 and sufficient file descriptors; review vendor host requirements and approve any sysctl changes. Do not run Sonar, ZAP and local image builds simultaneously on a small VM.

On a reviewed Ubuntu VM, `APPROVE=install make setup` installs apt prerequisites and Docker through its fingerprint-checked signed apt repository, then checksum-verifies pinned Minikube 1.36.0, kubectl 1.33.4, Helm 3.18.6 and Terraform 1.14.3 into ignored `.local/bin`. Set `export PATH="$PWD/.local/bin:$PATH"` afterward. This installer has not been executed in this session. It does not configure root-equivalent Docker group access automatically. Check all version support windows against VERSION_MATRIX.md before trusting this lab on a network.
