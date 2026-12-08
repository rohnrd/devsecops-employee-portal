# Architecture decisions

- ADR 001: Preserve requested Spring Boot 3.x API baseline by pinning 3.5.16. Official release notes describe it as the last OSS 3.5 release. This conflicts with the request for a maintained free 3.x baseline on 2026-12-09. This lab is not claimed to meet that support requirement; a supported Spring Boot 4.x migration requires compatibility testing and a deliberate baseline change.
- ADR 002: kube-prometheus-stack is the sole owner of Grafana/Alertmanager/exporters. Terraform does not install duplicate releases.
- ADR 003: Vault Helm wait=false avoids waiting for readiness before manual initialization/unseal. Subsequent application bootstrap waits for credentials and health.
- ADR 004: Separate PVC with Helm keep and Argo Prune=false/Delete=false protects database data. It does not protect against minikube delete or VM disk loss.
- ADR 005: Ingress disabled; use loopback port-forward. Optional class is Traefik, not the retired ingress-nginx design. No unverified controller is silently installed.
- ADR 006: Local HTTP and unauthenticated Vault telemetry are limited lab exceptions. Production requires TLS and authenticated telemetry. Swagger UI may require a narrowly scoped CSP adjustment after browser verification; global CSP must remain restrictive.
- ADR 007: Strict main-only self-hosted publication and GitOps PR promotion avoid inbound cluster access and branch protection bypass. DEMO does not publish.
- ADR 008: Bootstrap CSS is downloaded with a pinned checksum during preparation and packaged locally. It is never fetched from a CDN at runtime.
