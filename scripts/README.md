# scripts

Developer helper scripts. All scripts must be safe to run repeatedly, must not contain
secrets, and should be read-only unless their name makes the side effect obvious.

| Script | Purpose |
|---|---|
| `check-prereqs.sh` | Read-only check of required tool versions, Docker daemon status and port conflicts. |
