# NEXUS — AI-Powered Engineering Workspace

NEXUS is a multi-tenant SaaS workspace for engineering teams with built-in
**conversation intelligence**. Teams upload meeting recordings or transcripts; an
asynchronous pipeline transcribes them, extracts action items, decisions and blockers
with an LLM (each linked to the exact transcript lines), turns accepted action items into
tasks, and makes every conversation searchable with cited answers.

> **Status:** 🚧 Early development — repository initialized (milestone M0).
> No application code yet. See [PROJECT_PROGRESS.md](PROJECT_PROGRESS.md).

---

## Planned features

- **Conversation intelligence** — upload calls/transcripts; async pipeline extracts action items, decisions and blockers with source citations
- **Projects, tasks & sprints** — plan and track engineering work
- **Real-time collaboration** — live updates across team members
- **Documents** — team knowledge base and document management
- **AI-powered RAG** — ask questions grounded in your team's documents
- **AI tool calling** — let the assistant create and update work items on your behalf
- **GitHub integration** — link repositories, PRs and issues to work items
- **Analytics** — delivery and team insights

## Architecture

```
            ┌──────────────┐
 Browser ──▶│   frontend   │  React · TypeScript · Vite · Tailwind
            └──────┬───────┘
                   │ REST / SSE (/api/v1)
            ┌──────▼───────┐   XADD jobs    ┌─────────────────┐
            │  backend API │ ─────────────▶ │  Redis Streams  │
            │   FastAPI    │ ◀── progress ─ │ (+ cache, rate  │
            └──────┬───────┘    pub/sub     │  limits, pubsub)│
                   │                        └────────┬────────┘
                   │                                 │ XREADGROUP
            ┌──────▼───────┐                ┌────────▼────────┐
            │  PostgreSQL  │ ◀───────────── │ pipeline workers│ transcribe → analyze (LLM) → embed
            │  + pgvector  │    results     │ (same codebase) │
            └──────────────┘                └─────────────────┘
```

- **backend API** is the only public API and the system of record (auth, tenancy, business logic).
- **pipeline workers** run from the same `backend/` codebase and process jobs from Redis Streams (idempotent handlers, retries, dead-letter stream).
- **PostgreSQL + pgvector** stores relational data, transcripts and vector embeddings.
- **Redis** provides the job queue, caching, rate limiting and pub/sub.

Details: [docs/architecture/](docs/architecture/) · Decisions: [docs/adr/](docs/adr/)

## Tech stack

| Layer | Technology |
|---|---|
| Frontend | React, TypeScript, Vite, Tailwind CSS |
| Backend + workers | Python 3.12, FastAPI, Pydantic v2, SQLAlchemy 2.0 (async), Alembic, uv |
| Job queue | Redis Streams (consumer groups) |
| Data | PostgreSQL 17 + pgvector, Redis 7 |
| Infra | Docker, Docker Compose |
| CI/CD | GitHub Actions |

## Repository layout

| Path | Purpose |
|---|---|
| [`frontend/`](frontend/) | Web client |
| [`backend/`](backend/) | Main API and pipeline workers (FastAPI) |
| [`infrastructure/`](infrastructure/) | Docker and database configuration |
| [`docs/`](docs/) | Architecture, ADRs, API contracts, runbooks |
| [`scripts/`](scripts/) | Developer helper scripts |
| [`.github/workflows/`](.github/workflows/) | CI pipelines |
| [`CLAUDE.md`](CLAUDE.md) | Conventions and rules for AI coding assistants |
| [`PROJECT_PROGRESS.md`](PROJECT_PROGRESS.md) | Milestones and status |

## Getting started

### Prerequisites

- Git
- Docker Desktop (running) with Docker Compose v2
- Python 3.12+ and [uv](https://docs.astral.sh/uv/) — from milestone M2
- Node.js 20+ and npm — from milestone M3

Check your machine:

```bash
./scripts/check-prereqs.sh
```

### Start local infrastructure

```bash
cp .env.example .env        # then replace every "change-me" value
docker compose up -d
docker compose ps           # postgres and redis should be "healthy"
```

| Service | Host address | Notes |
|---|---|---|
| PostgreSQL | `localhost:5433` | Port 5433 avoids clashing with a local Postgres on 5432 (`POSTGRES_HOST_PORT`) |
| Redis | `localhost:6379` | Password from `REDIS_PASSWORD` |

Connect to the database:

```bash
psql -h localhost -p 5433 -U nexus -d nexus   # values from your .env
```

## Contributing

- Branches: `feature/…`, `fix/…`, `chore/…`
- Commits: [Conventional Commits](https://www.conventionalcommits.org/)
- Coding conventions: see [CLAUDE.md](CLAUDE.md)
- Significant decisions: add an ADR in [docs/adr/](docs/adr/)

## Security

Never commit secrets. `.env` is git-ignored; `.env.example` contains placeholders only.
