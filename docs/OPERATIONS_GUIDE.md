# Operations

Daily stop: make local-down or make stop; both preserve data. After restart unseal Vault, check VSO and rollout health, then e2e. Back up before upgrades. Password rotation: maintenance window, backup first; stop application writes; establish a protected PostgreSQL session using old credentials; use psql interactive \password portal so new password is not in argv/logs; update Vault secret with the same new value via protected input; wait for VSO synchronization; restart PostgreSQL and application to refresh env; verify readiness/CRUD/exporter; retain a secured rollback credential until verified. PostgreSQL existing data is never reinitialized to rotate a password. If a step fails, restore coordinated old credential values and restart dependents. Never print Secret contents in diagnostics.

See [RUN_APPLICATION.md](../RUN_APPLICATION.md) for the ordered execution manual and [FINAL_VALIDATION_REPORT.md](FINAL_VALIDATION_REPORT.md) for actual evidence.
