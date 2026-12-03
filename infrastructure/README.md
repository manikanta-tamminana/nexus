# infrastructure

Configuration for local and CI infrastructure, used by the root `docker-compose.yml`.

| Path | Purpose |
|---|---|
| `postgres/init/` | SQL scripts run **once**, on first creation of the Postgres data volume (alphabetical order). |

**Notes**
- Init scripts only run against an empty volume. To re-run them locally:
  `docker compose down -v && docker compose up -d` (⚠️ deletes local DB data).
- Application schema belongs in backend Alembic migrations, **not** here. Init scripts are
  limited to cluster-level setup such as extensions.
- Kafka and Kubernetes are out of scope (see `CLAUDE.md`).
