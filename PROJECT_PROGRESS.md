# NEXUS — Project Progress

Legend: ⏳ Pending · 🚧 In progress · ✅ Done · ⛔ Blocked

_Last updated: 2026-11-28_

## Milestones

| # | Milestone | Status | Scope |
|---|---|---|---|
| M0 | Repository initialization | 🚧 In progress | Monorepo structure, docs, `.gitignore`, `.env.example`, Compose for Postgres + Redis, CI skeleton |
| M1 | Infrastructure baseline | ⏳ Pending | Verify Compose stack healthy, pgvector enabled, CI validates infra, local runbook |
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
- [ ] Set `JAVA_HOME` to JDK 21 locally
- [ ] Start Docker Desktop and verify `docker compose up -d` → both services healthy
- [ ] Initial commit and push to GitHub remote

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
