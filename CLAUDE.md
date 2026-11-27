# CLAUDE.md — NEXUS

Guidance for Claude Code (and any AI coding assistant) working in this repository.
Read this file fully before making changes. Keep it up to date when decisions change.

---

## 1. Project context

**NEXUS — AI-Powered Engineering Workspace** is a multi-tenant SaaS application for
engineering teams. Planned capabilities:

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
| Main backend | Java 21, Spring Boot 3.x, Spring Security, Spring Data JPA, Maven | `backend/` — the only public API |
| AI service | Python 3.11+, FastAPI | `ai-service/` — internal only |
| Database | PostgreSQL 17 + pgvector | single DB, schema migrations via Flyway (backend-owned) |
| Cache | Redis 7 | caching, rate limiting, pub/sub for real-time fan-out |
| Infrastructure | Docker, Docker Compose | `docker-compose.yml`, `infrastructure/` |
| CI/CD | GitHub Actions | `.github/workflows/` |

**Explicitly out of scope:** Kafka, Kubernetes. Do not introduce them or any other new
infrastructure component without an approved ADR in `docs/adr/`.

### Local environment notes
- The developer's machine runs a Homebrew PostgreSQL on port **5432**. The Docker
  PostgreSQL is exposed on **5433** by default (`POSTGRES_HOST_PORT`).
- Homebrew Maven defaults to JDK 26 unless `JAVA_HOME` points at JDK 21. Builds must
  target Java 21 (`maven.compiler.release=21`); prefer the Maven Wrapper (`./mvnw`).

---

## 3. Architecture principles

1. **Backend is the system of record and the only public entry point.** The frontend
   talks only to the Spring Boot backend. The AI service is called by the backend over
   an internal network with a service token; it is never exposed to browsers.
2. **Multi-tenancy is non-negotiable.** Every tenant-scoped table has a non-null
   `tenant_id`. Every query on tenant data is filtered by tenant — enforced centrally
   (e.g. Hibernate filter / repository base class), not by remembering to add a `WHERE`.
   Tenant identity comes from the authenticated principal, never from client input.
   RAG retrieval and AI tool calls are tenant-scoped too.
3. **Schema ownership.** The backend owns the schema and all migrations (Flyway). The AI
   service may read/write only its own designated tables (e.g. embeddings) and must not
   run migrations.
4. **Configuration via environment.** No credentials, URLs or keys in source code.
   Everything comes from environment variables; `.env.example` documents every variable.
5. **Stateless services.** Session/state lives in PostgreSQL or Redis so services can be
   restarted and scaled freely.
6. **Contract-first APIs.** REST APIs are versioned (`/api/v1/...`) and documented with
   OpenAPI. Use DTOs at boundaries — never expose JPA entities directly.
7. **Security by default.** Deny-by-default authorization, input validation at the edge,
   least-privilege credentials, audit logging for sensitive actions.
8. **AI safety.** AI tool calls go through an allow-listed set of backend operations that
   enforce the same authorization as human users. Treat document content as untrusted
   input (prompt injection). Never send one tenant's data into another tenant's context.
9. **Observability.** Structured (JSON) logs with a correlation/request ID propagated
   across services. Health endpoints for every service (`/actuator/health`, `/health`).
10. **Simplicity first.** Modular monolith in the backend (package-by-feature). Add new
    services or infrastructure only with a documented reason (ADR).

---

## 4. Repository layout

```
frontend/            React + TS + Vite + Tailwind app
backend/             Spring Boot application (Maven)
ai-service/          FastAPI service (RAG, embeddings, tool calling)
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

### Java / Spring Boot (`backend/`)
- Java 21; use records for DTOs, `var` sparingly, no Lombok unless agreed via ADR.
- Package-by-feature: `com.nexus.<feature>.{api,application,domain,infrastructure}`.
- Constructor injection only (no field `@Autowired`).
- Controllers are thin; business logic in services; persistence behind repositories.
- Validate input with Bean Validation (`@Valid`); map errors to RFC 7807 problem details.
- Migrations: Flyway, `V<n>__<description>.sql`, never edit an applied migration.
- Tests: JUnit 5, AssertJ, Mockito; integration tests with Testcontainers (PostgreSQL).
- Format: Google Java Style (4-space indent per `.editorconfig`).

### TypeScript / React (`frontend/`)
- `strict: true`. No `any` without a justifying comment.
- Function components + hooks. Co-locate component, styles and tests by feature.
- Server state via a query library (e.g. TanStack Query); avoid ad-hoc global state.
- Tailwind for styling; extract reusable UI into `components/ui`.
- Only `VITE_`-prefixed env vars reach the browser — never put secrets there.
- Lint/format: ESLint + Prettier. Tests: Vitest + Testing Library.

### Python / FastAPI (`ai-service/`)
- Python 3.11+, full type hints, Pydantic models for all request/response bodies.
- Async endpoints; no blocking I/O in the event loop.
- Settings via `pydantic-settings` reading environment variables.
- Lint/format: Ruff. Type check: mypy. Tests: pytest.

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
