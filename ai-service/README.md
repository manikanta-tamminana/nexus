# ai-service

Internal AI service for NEXUS.

**Planned stack:** Python 3.11+, FastAPI, Pydantic / pydantic-settings, pgvector client, Ruff, mypy, pytest.

**Responsibilities**
- Document chunking and embedding generation (stored in PostgreSQL via pgvector).
- Tenant-scoped retrieval for RAG.
- LLM orchestration and tool-call planning; tool *execution* is delegated back to the backend so normal authorization applies.

**Boundaries**
- Internal only: reachable from the backend, never from browsers.
- Does not run schema migrations — the backend owns the schema.

**Status:** ⏳ Not scaffolded yet — planned for milestone **M4**.
