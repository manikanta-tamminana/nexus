# CLAUDE.md — NEXUS

Guidance for Claude Code (and any AI coding assistant) working in this repository.
Read this file fully before making changes. Keep it up to date when decisions change.

---

## 1. Project context

**NEXUS — AI-Powered Engineering Workspace** is a multi-tenant SaaS application for
engineering teams. Planned capabilities:

- **Conversation intelligence:** ingest meeting recordings/transcripts, extract action
  items, decisions and blockers with an LLM (each linked to its source transcript
  segments), and turn accepted action items into tasks
- Project management: projects, tasks, sprints
- Real-time collaboration
- Document management
- AI-powered RAG (retrieval-augmented generation) over team documents
- AI tool calling (agents acting on workspace data)
- GitHub integration
- Analytics

**Working model:** the developer uses Claude Code as the coding assistant and a separate
technical mentor for design guidance. Work proceeds milestone by milestone (see
`PROJECT_PROGRESS.md`). Do not jump ahead to later milestones.

---

## 2. Technology stack

| Layer | Technology | Notes |
|---|---|---|
| Frontend | React, TypeScript (strict), Vite, Tailwind CSS | `frontend/` |
| Backend | Python 3.12, FastAPI, Pydantic v2, SQLAlchemy 2.0 (async), Alembic, uv | `backend/` — the only public API; also runs the pipeline workers ([ADR-0002](docs/adr/0002-fastapi-core-backend.md)) |
| Database | PostgreSQL 17 + pgvector | single DB, schema migrations via Alembic (backend-owned) |
| Cache / queue | Redis 7 | caching, rate limiting, pub/sub, **Redis Streams** job queue for workers |
| Infrastructure | Docker, Docker Compose | `docker-compose.yml`, `infrastructure/` |
| CI/CD | GitHub Actions | `.github/workflows/` |

**Explicitly out of scope:** Kafka, Kubernetes. Do not introduce them or any other new
infrastructure component without an approved ADR in `docs/adr/`.

### Local environment notes
- The developer's machine runs a Homebrew PostgreSQL on port **5432**. The Docker
  PostgreSQL is exposed on **5433** by default (`POSTGRES_HOST_PORT`).
- Python dependencies are managed with `uv` (`uv sync`, `uv run ...`) inside `backend/`.

---

## 3. Architecture principles

1. **Backend is the system of record and the only public entry point.** The frontend
   talks only to the FastAPI backend. Long-running work (transcription, LLM calls,
   embeddings) runs in worker processes fed by Redis Streams, never inside a request:
   the API returns `202 Accepted` with a job reference.
2. **Multi-tenancy is non-negotiable.** Every tenant-scoped table has a non-null
   `tenant_id`. Every query on tenant data is filtered by tenant — enforced centrally
   (e.g. a tenant-scoped repository base / session helper), not by remembering to add a `WHERE`.
   Tenant identity comes from the authenticated principal, never from client input.
   RAG retrieval and AI tool calls are tenant-scoped too.
3. **Schema ownership.** All schema changes go through Alembic migrations in `backend/`.
   Workers share the backend's models and never create tables themselves.
3a. **Reliable jobs.** Queue delivery is at-least-once: every job handler must be
   idempotent (idempotency key per entity + stage), retried with backoff, and moved to
   a dead-letter stream after the retry limit.
4. **Configuration via environment.** No credentials, URLs or keys in source code.
   Everything comes from environment variables; `.env.example` documents every variable.
5. **Stateless services.** Session/state lives in PostgreSQL or Redis so services can be
   restarted and scaled freely.
6. **Contract-first APIs.** REST APIs are versioned (`/api/v1/...`) and documented with
   OpenAPI. Use Pydantic schemas at boundaries — never return ORM models directly.
7. **Security by default.** Deny-by-default authorization, input validation at the edge,
   least-privilege credentials, audit logging for sensitive actions.
8. **AI safety.** AI tool calls go through an allow-listed set of backend operations that
   enforce the same authorization as human users. Treat document content as untrusted
   input (prompt injection). Never send one tenant's data into another tenant's context.
9. **Observability.** Structured (JSON) logs with a correlation/request ID propagated
   across API and workers. Health endpoints: `/health` (liveness), `/ready` (DB + Redis).
10. **Simplicity first.** Modular monolith in the backend (package-by-feature). Add new
    services or infrastructure only with a documented reason (ADR).

---

## 4. Repository layout

```
frontend/            React + TS + Vite + Tailwind app
backend/             FastAPI application + pipeline workers (uv)
infrastructure/      Docker/DB config, init scripts
docs/                architecture, ADRs, API contracts, runbooks
scripts/             developer helper scripts
.github/workflows/   CI pipelines
```

---

## 5. Coding conventions

### General
- Small, focused changes. One concern per commit/PR.
- Write tests alongside code. No feature is "done" without tests.
- No commented-out code, no `TODO` without context (`TODO(M6): ...`).
- No secrets, tokens, or personal data in code, tests, fixtures, logs or commits.

### TypeScript / React (`frontend/`)
- `strict: true`. No `any` without a justifying comment.
- Function components + hooks. Co-locate component, styles and tests by feature.
- Server state via a query library (e.g. TanStack Query); avoid ad-hoc global state.
- Tailwind for styling; extract reusable UI into `components/ui`.
- Only `VITE_`-prefixed env vars reach the browser — never put secrets there.
- Lint/format: ESLint + Prettier. Tests: Vitest + Testing Library.

### Python / FastAPI (`backend/`)
- Python 3.12, full type hints (mypy strict), Pydantic models for all request/response bodies.
- Package-by-feature: `app/<feature>/{router,schemas,service,models,repository}.py`.
- Async endpoints and async DB access (SQLAlchemy 2.0 + asyncpg); no blocking I/O in the
  event loop. CPU-bound work belongs in workers.
- Dependencies via FastAPI `Depends`; thin routers, logic in services.
- Errors mapped to RFC 7807 problem details.
- Settings via `pydantic-settings` reading environment variables.
- Migrations: Alembic; never edit an applied migration.
- Lint/format: Ruff. Type check: mypy. Tests: pytest (+ pytest-asyncio); integration
  tests with Testcontainers (PostgreSQL, Redis).

### SQL / database
- `snake_case` table and column names; plural table names.
- Every table: `id` (UUID), `created_at`, `updated_at`; tenant tables add `tenant_id`.
- Index every foreign key and every `tenant_id`.

### Git
- Branches: `feature/<short-desc>`, `fix/<short-desc>`, `chore/<short-desc>`.
- Commits: Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`, `test:`, `refactor:`).
- `main` is always releasable; changes land via PR with green CI.

---

## 6. Rules for AI assistants working here

- **Inspect before changing.** Never assume what files exist; look first.
- **Never overwrite or delete existing work** without explicit approval.
- **Propose, then implement.** For structural changes (new directories, dependencies,
  services, infrastructure), present a plan and wait for approval.
- **Stay within the current milestone.** Check `PROJECT_PROGRESS.md`; don't implement
  features from later milestones.
- **No hardcoded credentials.** Use environment variables and update `.env.example`.
- **No new infrastructure** (Kafka, Kubernetes, extra databases, message brokers) without
  an approved ADR.
- **Explain decisions.** Summarize what changed and why; record significant decisions as
  ADRs and in the decision log in `PROJECT_PROGRESS.md`.
- **Update `PROJECT_PROGRESS.md`** when a milestone's status changes.

---

## 7. Common commands

```bash
# Infrastructure
cp .env.example .env            # first time only; then set passwords
docker compose up -d            # start PostgreSQL + Redis
docker compose ps               # verify both are healthy
docker compose down             # stop (data kept in named volumes)

# Environment check
./scripts/check-prereqs.sh
```

Service-specific build/test commands will be added here as each service is scaffolded.
