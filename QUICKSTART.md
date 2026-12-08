# Quickstart

Prerequisites: Docker Engine/Compose, curl, OpenSSL, Python 3. On Ubuntu use the installation guide. Allocate disk before building; approximately 6 GB free on the development Mac is insufficient for the full lab.

```bash
make check
make configure
scripts/vendor-assets.sh
make local-up
make e2e
```

Open http://127.0.0.1:8080 and http://127.0.0.1:8080/swagger-ui/index.html. Startup runs Flyway and the explicit demo profile seeds fictional records.

```bash
docker compose logs --tail=100 portal
make local-down
```

Stopping preserves the database volume. Never run `docker compose down -v` unless intentionally deleting data. If a build fails, see docs/TROUBLESHOOTING.md. For Kubernetes, use the complete sequence in RUN_APPLICATION.md rather than skipping directly to Argo CD.
