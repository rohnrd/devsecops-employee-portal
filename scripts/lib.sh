# Shared guards. Never enable shell tracing around secrets.
need() { command -v "$1" >/dev/null || { echo "Missing prerequisite: $1" >&2; exit 2; }; }
confirm() { [[ "${APPROVE:-}" == "$1" ]] || { echo "Review the operation, then explicitly set APPROVE=$1" >&2; exit 3; }; }
cluster() { need kubectl; [[ "$(kubectl config current-context)" == "${KUBE_CONTEXT:-minikube}" ]] || { echo 'Refusing unexpected Kubernetes context' >&2; exit 3; }; }
ubuntu() { [[ "$(uname -s)" == Linux && -r /etc/os-release ]] || { echo 'Deployment requires Ubuntu 24.04' >&2; exit 2; }; source /etc/os-release; [[ "$ID" == ubuntu && "$VERSION_ID" == 24.04 ]] || exit 2; }
