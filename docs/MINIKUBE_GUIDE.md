# Minikube

Ubuntu only: APPROVE=infrastructure scripts/start-minikube.sh. It checks memory, CPU and free disk before starting Kubernetes 1.33.4. Customize MINIKUBE_MEMORY=6144 and MINIKUBE_CPUS=3. make stop preserves local volumes. minikube delete destroys local storage. For ingress, install a reviewed pinned Traefik chart separately; default access is loopback port-forward.

See [RUN_APPLICATION.md](../RUN_APPLICATION.md) for the ordered execution manual and [FINAL_VALIDATION_REPORT.md](FINAL_VALIDATION_REPORT.md) for actual evidence.
