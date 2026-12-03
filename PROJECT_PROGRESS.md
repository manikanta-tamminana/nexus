# NEXUS — Project Progress

Legend: ⏳ Pending · 🚧 In progress · ✅ Done · ⛔ Blocked

_Last updated: 2026-12-03_

## Milestones

| # | Milestone | Status | Scope |
|---|---|---|---|
| M0 | Repository initialization | 🚧 In progress | Monorepo structure, docs, `.gitignore`, `.env.example`, Compose for Postgres + Redis, CI skeleton |
| M1 | Infrastructure baseline | ✅ Done (locally) — CI run pending first push | Verify Compose stack healthy, pgvector enabled, CI validates infra, local runbook |
| M2 | Backend skeleton (FastAPI) | ⏳ Pending | uv project, FastAPI app factory, settings, `/health` + `/ready`, async SQLAlchemy + Alembic, JSON logs with request IDs, RFC 7807 errors, Ruff/mypy/pytest + Testcontainers, Dockerfile, CI job; remove `ai-service/` |
| M3 | Authentication & multi-tenancy | ⏳ Pending | Users, workspaces (tenants), memberships, roles, JWT access + rotating refresh tokens, central tenant scoping |
| M4 | Projects & tasks | ⏳ Pending | Core domain model and REST APIs, cursor pagination, optimistic locking |
| M5 | Conversation ingestion & job pipeline | ⏳ Pending | Upload API (`202 Accepted`), Redis Streams consumer groups, worker runner, idempotent handlers, retries with backoff, dead-letter stream, jobs table, SSE progress |
| M6 | Transcription & LLM extraction | ⏳ Pending | Speech-to-text, transcript segments, schema-validated extraction of action items/decisions/blockers with segment citations, accept → task |
| M7 | Search & cited Q&A | ⏳ Pending | Embeddings (pgvector, HNSW), PostgreSQL full-text, hybrid retrieval, cited answers, refusal without evidence |
| M8 | Performance & observability | ⏳ Pending | Redis cache-aside + invalidation, token-bucket rate limiting, Prometheus metrics, load test with recorded p95 |
| M9 | Frontend | ⏳ Pending | Vite + React + TS + Tailwind views for conversations, insights, tasks and search |
| M10 | GitHub integration | ⏳ Pending | Webhooks with HMAC verification and delivery de-duplication, linking PRs to tasks |
| M11 | Deployment & hardening | ⏳ Pending | Deploy via GitHub Actions, security review, runbooks |

## M0 — Repository initialization

- [x] Inspect environment and tool versions
- [x] Create monorepo directory structure
- [x] README.md, CLAUDE.md, PROJECT_PROGRESS.md
- [x] `.gitignore`, `.env.example`, `.editorconfig`
- [x] `docker-compose.yml` (PostgreSQL + pgvector, Redis, with health checks)
- [x] Docs skeleton and ADR-0001
- [x] CI skeleton (`.github/workflows/ci.yml`)
- [x] Start Docker Desktop and verify `docker compose up -d` → both services healthy (done in M1)
- [x] Initial commit (`201779a`)
- [ ] Push to GitHub remote (no remote configured yet)
- [x] ~~Set `JAVA_HOME` to JDK 21 locally~~ — no longer needed (ADR-0002: backend is Python)

## M1 — Infrastructure baseline (verified 2026-11-28)

- [x] Local `.env` created from `.env.example` with random 48-char hex passwords (git-ignored, mode 600)
- [x] `docker compose up -d --wait` → `postgres` and `redis` both **healthy** (0 failing checks, 0 restarts)
- [x] PostgreSQL 17.12 reachable in-container and from host on `127.0.0.1:5433` with password auth; wrong password rejected
- [x] Extensions installed by init script: `vector 0.8.7`, `pgcrypto 1.3`; vector distance query returns correct result
- [x] Redis 7.4.12: authenticated `PING` → `PONG`; unauthenticated → `NOAUTH`; set/get/del round-trip OK; `appendonly yes`
- [x] Named volumes `nexus_postgres-data`, `nexus_redis-data` mounted; data survives `docker compose restart`
- [x] Logs reviewed: no unexpected errors (image's default in-container `trust` warning is expected)
- [x] No application tables created; no secrets in tracked files
- [ ] CI `infrastructure` job passes on GitHub (needs remote + push)

Notes:
- Image tags `pg17` / `7-alpine` float on patch versions; consider pinning digests for reproducibility later.

## Decision log

| Date | Decision | Reference |
|---|---|---|
| 2026-11-28 | Monorepo with `frontend/`, `backend/`, `ai-service/`, `infrastructure/` | [ADR-0001](docs/adr/0001-monorepo-structure.md) |
| 2026-11-28 | Docker PostgreSQL exposed on host port 5433 (local Postgres occupies 5432) | `.env.example` |
| 2026-11-28 | Compose contains only Postgres + Redis until app services have Dockerfiles and health endpoints | `docker-compose.yml` |
| 2026-12-03 | Core backend in Python/FastAPI with in-repo pipeline workers on Redis Streams; Spring Boot and separate `ai-service` dropped; Alembic replaces Flyway. Milestones M2–M12 re-planned as M2–M11 | [ADR-0002](docs/adr/0002-fastapi-core-backend.md) |

## Change history

| Date | Change |
|---|---|
| 2026-11-28 | Repository initialized (M0) |
| 2026-11-28 | Local infrastructure verified: Postgres + pgvector and Redis healthy (M1) |
| 2026-12-03 | Backend stack changed to FastAPI (ADR-0002); milestones re-planned; prerequisite script updated and shellcheck CI failure fixed |
