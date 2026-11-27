# NEXUS — AI-Powered Engineering Workspace

NEXUS is a multi-tenant SaaS workspace for engineering teams. It brings project
management, real-time collaboration, documentation and AI assistance into a single
place — with AI that understands your team's own documents and can act on your
workspace through safe, permission-checked tools.

> **Status:** 🚧 Early development — repository initialized (milestone M0).
> No application code yet. See [PROJECT_PROGRESS.md](PROJECT_PROGRESS.md).

---

## Planned features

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
                   │ REST / WebSocket (/api/v1)
            ┌──────▼───────┐         internal         ┌──────────────┐
            │   backend    │ ───────────────────────▶ │  ai-service  │
            │ Spring Boot  │                          │   FastAPI    │
            └──┬────────┬──┘                          └──────┬───────┘
               │        │                                    │
        ┌──────▼──┐  ┌──▼─────┐                               │
        │Postgres │  │ Redis  │◀──────────────────────────────┘
        │+pgvector│  └────────┘     (embeddings in Postgres/pgvector)
        └─────────┘
```

- **backend** is the only public API and the system of record (auth, tenancy, business logic).
- **ai-service** is internal: embeddings, retrieval and LLM orchestration.
- **PostgreSQL + pgvector** stores relational data and vector embeddings.
- **Redis** provides caching, rate limiting and pub/sub.

Details: [docs/architecture/](docs/architecture/) · Decisions: [docs/adr/](docs/adr/)

## Tech stack

| Layer | Technology |
|---|---|
| Frontend | React, TypeScript, Vite, Tailwind CSS |
| Backend | Java 21, Spring Boot, Spring Security, Spring Data JPA, Maven |
| AI service | Python, FastAPI |
| Data | PostgreSQL 17 + pgvector, Redis 7 |
| Infra | Docker, Docker Compose |
| CI/CD | GitHub Actions |

## Repository layout

| Path | Purpose |
|---|---|
| [`frontend/`](frontend/) | Web client |
| [`backend/`](backend/) | Main API (Spring Boot) |
| [`ai-service/`](ai-service/) | Internal AI service (FastAPI) |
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
- Java 21 (with `JAVA_HOME` pointing to it) and Maven 3.9+ — from milestone M2
- Node.js 20+ and npm — from milestone M3
- Python 3.11+ — from milestone M4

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
