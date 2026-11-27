# NEXUS — Project Progress

Legend: ⏳ Pending · 🚧 In progress · ✅ Done · ⛔ Blocked

_Last updated: 2026-11-28_

## Milestones

| # | Milestone | Status | Scope |
|---|---|---|---|
| M0 | Repository initialization | 🚧 In progress | Monorepo structure, docs, `.gitignore`, `.env.example`, Compose for Postgres + Redis, CI skeleton |
| M1 | Infrastructure baseline | ✅ Done (locally) — CI run pending first push | Verify Compose stack healthy, pgvector enabled, CI validates infra, local runbook |
| M2 | Backend skeleton | ⏳ Pending | Spring Boot 3 / Java 21 / Maven Wrapper, Actuator health, Flyway, Testcontainers, Dockerfile, CI job |
| M3 | Frontend skeleton | ⏳ Pending | Vite + React + TS + Tailwind, lint/test setup, API client, Dockerfile, CI job |
| M4 | AI service skeleton | ⏳ Pending | FastAPI, `/health`, settings, Ruff/mypy/pytest, Dockerfile, CI job |
| M5 | Authentication & multi-tenancy | ⏳ Pending | Spring Security, users, tenants, memberships, roles, tenant isolation enforcement |
| M6 | Projects, tasks & sprints | ⏳ Pending | Core domain model and APIs, frontend views |
| M7 | Real-time collaboration | ⏳ Pending | WebSocket/STOMP, Redis pub/sub fan-out, presence |
| M8 | Document management | ⏳ Pending | Documents, versions, storage, permissions |
| M9 | AI-powered RAG | ⏳ Pending | Chunking, embeddings (pgvector), tenant-scoped retrieval, grounded answers with citations |
| M10 | AI tool calling | ⏳ Pending | Allow-listed, permission-checked tools for the assistant |
| M11 | GitHub integration | ⏳ Pending | GitHub App, webhooks, linking PRs/issues to tasks |
| M12 | Analytics & hardening | ⏳ Pending | Metrics dashboards, observability, security review, performance |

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
- [ ] Set `JAVA_HOME` to JDK 21 locally (required before M2; shell config is changed by the developer)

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

## Change history

| Date | Change |
|---|---|
| 2026-11-28 | Repository initialized (M0) |
| 2026-11-28 | Local infrastructure verified: Postgres + pgvector and Redis healthy (M1) |
