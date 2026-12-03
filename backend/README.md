# backend

Main API, system of record and pipeline workers for NEXUS ([ADR-0002](../docs/adr/0002-fastapi-core-backend.md)).

**Planned stack:** Python 3.12, FastAPI, Pydantic v2, pydantic-settings, SQLAlchemy 2.0 (async, asyncpg),
Alembic, Redis (Streams, cache), uv, Ruff, mypy, pytest + Testcontainers.

**Responsibilities**
- The only public API (`/api/v1/...`) and server-sent events for progress.
- Authentication, authorization and tenant isolation.
- Business logic for projects, tasks, conversations, insights, search, GitHub integration, analytics.
- Owns the database schema and all Alembic migrations.
- Pipeline workers (same codebase): transcription, LLM extraction, embeddings, consuming Redis Streams.

**Status:** ⏳ Not scaffolded yet — planned for milestone **M2**.
