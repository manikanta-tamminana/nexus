# Architecture

High-level design documents for NEXUS. To be expanded as milestones progress.

## Current overview

- **frontend** (React) → **backend** (Spring Boot, only public API) → **ai-service** (FastAPI, internal).
- **PostgreSQL + pgvector**: relational data and embeddings. **Redis**: cache, rate limits, pub/sub.
- Multi-tenancy: shared database, `tenant_id` on every tenant-scoped row, enforced centrally in the backend.

See the root [README](../../README.md) for the diagram and [CLAUDE.md](../../CLAUDE.md) for the architecture principles.

## Planned documents
- `system-overview.md` — components and their interactions
- `multi-tenancy.md` — tenant isolation model and enforcement
- `ai-architecture.md` — RAG pipeline and tool-calling flow
