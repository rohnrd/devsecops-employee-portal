#!/usr/bin/env bash
# Usage: APPROVE=install scripts/setup-prereqs.sh; Ubuntu 24.04 only.
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
ubuntu
confirm install
need sudo
need timeout
case "$(uname -m)" in x86_64) arch=amd64 ;; aarch64|arm64) arch=arm64 ;; *) echo 'Unsupported CPU'; exit 2 ;; esac
# Package signatures are checked by apt. This command is never run automatically.
timeout 300 sudo apt-get update
timeout 600 sudo apt-get install -y openjdk-21-jdk maven git curl ca-certificates openssl python3 python3-venv unzip gnupg
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p .local/bin
fetch() { curl --fail --location --retry 2 --connect-timeout 10 --max-time 180 "$1" -o "$2"; }
verify() { local expected; expected=$(awk '{print $1;exit}' "$2"); [[ "$expected" =~ ^[a-fA-F0-9]{64}$ ]]; printf '%s  %s\n' "$expected" "$1" | sha256sum --check --status; }
# Docker official signed apt repository. Refuse an unexpected signing fingerprint.
if ! command -v docker >/dev/null || ! docker compose version >/dev/null 2>&1; then
 fetch https://download.docker.com/linux/ubuntu/gpg "$work/docker.asc"
 fingerprint=$(gpg --show-keys --with-colons "$work/docker.asc" | awk -F: '$1=="fpr" {print $10;exit}')
 [[ "$fingerprint" == 9DC858229FC7DD38854AE2D88D81803C0EBFCD88 ]] || { echo 'Docker signing key changed; review required'; exit 1; }
 sudo install -m 0755 -d /etc/apt/keyrings
 sudo install -m 0644 "$work/docker.asc" /etc/apt/keyrings/docker.asc
 printf 'deb [arch=%s signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu noble stable\n' "$arch" | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
 timeout 300 sudo apt-get update
 timeout 600 sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
fi
fetch "https://github.com/kubernetes/minikube/releases/download/v1.36.0/minikube-linux-$arch" "$work/minikube"
fetch "https://github.com/kubernetes/minikube/releases/download/v1.36.0/minikube-linux-$arch.sha256" "$work/minikube.sha256"
verify "$work/minikube" "$work/minikube.sha256"
install -m 0755 "$work/minikube" .local/bin/minikube
fetch "https://dl.k8s.io/release/v1.33.4/bin/linux/$arch/kubectl" "$work/kubectl"
fetch "https://dl.k8s.io/release/v1.33.4/bin/linux/$arch/kubectl.sha256" "$work/kubectl.sha256"
verify "$work/kubectl" "$work/kubectl.sha256"
install -m 0755 "$work/kubectl" .local/bin/kubectl
fetch "https://get.helm.sh/helm-v3.18.6-linux-$arch.tar.gz" "$work/helm.tar.gz"
fetch "https://get.helm.sh/helm-v3.18.6-linux-$arch.tar.gz.sha256sum" "$work/helm.sha256"
verify "$work/helm.tar.gz" "$work/helm.sha256"
tar -xzf "$work/helm.tar.gz" -C "$work" "linux-$arch/helm"
install -m 0755 "$work/linux-$arch/helm" .local/bin/helm
fetch "https://releases.hashicorp.com/terraform/1.14.3/terraform_1.14.3_linux_$arch.zip" "$work/terraform.zip"
fetch https://releases.hashicorp.com/terraform/1.14.3/terraform_1.14.3_SHA256SUMS "$work/terraform-sums"
awk -v file="terraform_1.14.3_linux_$arch.zip" '$2==file {print $1}' "$work/terraform-sums" > "$work/terraform.sha256"
verify "$work/terraform.zip" "$work/terraform.sha256"
unzip -q "$work/terraform.zip" terraform -d "$work"
install -m 0755 "$work/terraform" .local/bin/terraform
echo 'Installed verified tools into .local/bin. Add this directory to PATH in the current shell.'
echo 'Docker access must be configured deliberately; docker-group membership grants root-equivalent access.'
echo 'Run make doctor after configuring Docker access. Trivy and gh for the runner are separate prerequisites.'
