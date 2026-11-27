# Runbooks

## Local infrastructure

```bash
cp .env.example .env          # replace every "change-me"
docker compose up -d
docker compose ps             # expect postgres + redis "healthy"
```

### Troubleshooting

| Symptom | Fix |
|---|---|
| `Cannot connect to the Docker daemon` | Start Docker Desktop. |
| Port 5432 already in use | Expected if Homebrew Postgres runs locally — Docker Postgres uses `POSTGRES_HOST_PORT` (default 5433). |
| `POSTGRES_PASSWORD is required` | You haven't created `.env` — `cp .env.example .env`. |
| pgvector extension missing | Init scripts only run on a fresh volume: `docker compose down -v && docker compose up -d` (⚠️ deletes local data). |
| Maven builds with wrong JDK | `export JAVA_HOME="$(brew --prefix openjdk@21)/libexec/openjdk.jdk/Contents/Home"` |
