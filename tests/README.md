# Validation suites

- `make audit`: standard Python/Node/shell offline contracts.
- `make test`: Java 21/Maven, JUnit/Mockito plus real PostgreSQL Testcontainers; Docker required.
- `make e2e`: live same-origin API lifecycle; running app and BASE_URL required.
- `APPROVE=persistence-test make persistence-test`: existing loopback port-forward and approved PostgreSQL pod restart.
- `APPROVE=drift-test make drift-test`: live Argo healing assertion.
- Browser fixtures: create a virtualenv, install tests/smoke/requirements.txt, install Playwright Chromium or set CHROME_BIN, then run `python tests/smoke/browser.py`. This mocks APIs; it is frontend evidence only. Screenshots go to ignored reports/.
- `promtool check rules monitoring/alerts/portal-rules.yaml`: real PromQL syntax check; does not prove actual rules loaded in Prometheus.

Source reports and actual runtime evidence are separate. No unavailable scanner is treated as passed.
