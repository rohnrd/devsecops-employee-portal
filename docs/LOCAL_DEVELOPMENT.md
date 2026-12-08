# Local development

Use make configure, scripts/vendor-assets.sh, make local-up and make e2e. Host builds require Java 21/Maven; make test invokes all JUnit tests, including Docker-backed Testcontainers. Sources are backend/src/main/java/com/devsecops/portal; UI is frontend and copied by Maven resources into static. Do not edit generated target files. API list supports page=0,size=10,sort=firstName,direction=asc,search and department. Size is bounded to 100. Monetary values use BigDecimal/NUMERIC(14,2).

See [RUN_APPLICATION.md](../RUN_APPLICATION.md) for the ordered execution manual and [FINAL_VALIDATION_REPORT.md](FINAL_VALIDATION_REPORT.md) for actual evidence.
