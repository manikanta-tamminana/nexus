# ADR-0002: Python/FastAPI as the core backend

- **Status:** Accepted
- **Date:** 2026-12-03
- **Supersedes:** the Spring Boot backend in ADR-0001 and the original CLAUDE.md stack table

## Context
ADR-0001 planned a Spring Boot backend (public API, system of record) and a separate
FastAPI `ai-service`. No application code had been written for either (only M0/M1
infrastructure existed), so the language choice could still change at no cost.

Two forces changed the decision:

1. **Product focus.** NEXUS's core engine is now *conversation intelligence*: meeting
   recordings and transcripts are ingested, processed asynchronously (transcription,
   LLM extraction of action items, decisions and blockers, embeddings), and turned into
   tasks and searchable, cited answers. Nearly all of this is I/O-bound work against
   storage, LLM and speech-to-text APIs, where Python's ecosystem is strongest.
2. **Target role.** The project is meant to show Python backend skills: async APIs,
   SQL, Redis, queue-based processing and LLM integration.

With two languages (Java API + Python AI service), every pipeline feature would cross a
service boundary and need contracts, service auth and two build chains. That cost buys
nothing at this team size.

## Decision
- `backend/` is a **Python 3.12 FastAPI** application. It is the only public API and the
  system of record (auth, tenancy, business logic).
- The AI and processing pipeline runs as **worker processes from the same codebase**
  (`backend/`), not as a separate service. Workers consume jobs from **Redis Streams**
  (consumer groups) on the existing Redis instance. This adds no infrastructure.
- `ai-service/` is retired. If a separately deployed AI service is ever needed, it gets
  its own ADR.
- Stack: FastAPI, Pydantic v2, pydantic-settings, SQLAlchemy 2.0 (async, `asyncpg`),
  **Alembic** for migrations (replaces Flyway), `uv` for dependency management, Ruff,
  mypy, pytest and Testcontainers (PostgreSQL, Redis).

## Alternatives considered
- **Keep Spring Boot core + FastAPI AI service:** mature and strongly typed, but needs
  two stacks, contract versioning and service-to-service auth for every pipeline step,
  and it under-represents Python for the target role.
- **Go core API:** fast and simple to deploy, but the AI/LLM ecosystem is thinner and
  ramp-up would delay the product milestones. It may still appear later as a small,
  isolated component (e.g. a webhook ingester) under its own ADR.
- **Celery / RabbitMQ / Kafka for jobs:** each is a new broker or framework. Redis
  Streams provides consumer groups, acknowledgements and pending-entry reclaim on
  infrastructure we already run. Revisit if throughput or ordering needs outgrow it.

## Consequences
- One language, one build, one test suite for API and workers; pipeline steps are plain
  function calls plus queue hand-offs.
- Python lacks compile-time types: mitigated with strict mypy, Pydantic at every
  boundary and tests on every PR.
- The async discipline is mandatory: no blocking I/O in the event loop. CPU-bound work
  (e.g. local transcription) runs in workers, never in API processes.
- Docs updated: CLAUDE.md/AGENTS.md stack and conventions, README, architecture
  overview, `backend/README.md`, `PROJECT_PROGRESS.md` milestones.
- Follow-up: M2 scaffolds the FastAPI backend; the `ai-service/` placeholder directory is
  removed in that milestone.
