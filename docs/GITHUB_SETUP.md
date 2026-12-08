# GitHub setup

See RUN_APPLICATION.md chapter 3. Configure SECURITY_MODE=STRICT, SONAR_HOST_URL and SONAR_TOKEN. Enable packages:write and PR creation for the publishing workflow. A trusted main-only self-hosted runner needs Java 21, Maven, Docker, curl, Python 3, Trivy 0.76.2, Helm 3.18.6, gh and Git. Restrict runner access and do not run forks. CI is configured but has not executed remotely. No code is pushed by this implementation session.

See [RUN_APPLICATION.md](../RUN_APPLICATION.md) for the ordered execution manual and [FINAL_VALIDATION_REPORT.md](FINAL_VALIDATION_REPORT.md) for actual evidence.
