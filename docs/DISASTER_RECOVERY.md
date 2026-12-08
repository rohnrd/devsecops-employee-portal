# Disaster recovery

Capture an encrypted off-host database backup, Vault storage snapshot/copy with consistent shutdown, unseal material in separate custody, Git desired state and encrypted Terraform state. make backup uses pg_dump custom format. APPROVE=restore-test make restore FILE=... creates an isolated restore_test_TIMESTAMP database, restores with --exit-on-error and queries employee count. Main database replacement is not automated: obtain explicit approval, stop writes, preserve current data, validate isolated restore, schedule maintenance, perform DBA-approved replacement and verify migrations/counts/CRUD. Recover Vault storage and unseal before VSO. A single VM/PVC cannot survive disk loss without off-host copies. Git rollback restores image only, not incompatible schema migrations.

See [RUN_APPLICATION.md](../RUN_APPLICATION.md) for the ordered execution manual and [FINAL_VALIDATION_REPORT.md](FINAL_VALIDATION_REPORT.md) for actual evidence.
