# Testing

make audit validates offline source contracts, JSON/XML, DOM references and shell/JS syntax. make test uses JUnit/Mockito plus PortalIntegrationTest with a real PostgreSQL 17 Testcontainer and Flyway; unavailable Docker is a failed prerequisite, never a skipped pass. make e2e tests live HTTP CRUD, duplicate, invalid input, unknown client ID, asset and endpoint availability. APPROVE=drift-test make drift deliberately scales to zero and waits for GitOps repair. make backup and isolated restore verify recoverability without replacing main. Browser responsiveness, PVC persistence, Grafana data, CI scanner gates and known-good rollback need actual runtime validation. See FINAL_VALIDATION_REPORT.md.

See [RUN_APPLICATION.md](../RUN_APPLICATION.md) for the ordered execution manual and [FINAL_VALIDATION_REPORT.md](FINAL_VALIDATION_REPORT.md) for actual evidence.
