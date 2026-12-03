# Architecture

High-level design documents for NEXUS. To be expanded as milestones progress.

## Current overview

- **frontend** (React) → **backend** (FastAPI, only public API) → jobs on **Redis Streams** → **pipeline workers** (same codebase) — see [ADR-0002](../adr/0002-fastapi-core-backend.md).
- **PostgreSQL + pgvector**: relational data, transcripts and embeddings. **Redis**: job queue, cache, rate limits, pub/sub.
- Multi-tenancy: shared database, `tenant_id` on every tenant-scoped row, enforced centrally in the backend.

See the root [README](../../README.md) for the diagram and [CLAUDE.md](../../CLAUDE.md) for the architecture principles.

## Planned documents
- `system-overview.md` — components and their interactions
- `multi-tenancy.md` — tenant isolation model and enforcement
- `pipeline.md` — conversation ingestion → transcription → LLM extraction → embedding; retries and dead-lettering
- `ai-architecture.md` — RAG pipeline and tool-calling flow
