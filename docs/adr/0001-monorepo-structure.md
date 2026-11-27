# ADR-0001: Monorepo structure

- **Status:** Accepted
- **Date:** 2026-11-28

## Context
NEXUS consists of three deployable services (React frontend, Spring Boot backend,
FastAPI AI service) plus shared infrastructure, documentation and CI. The project is
developed by a small team (initially one developer with AI assistance) and the services
evolve together, especially their API contracts.

## Decision
Use a single repository with one top-level directory per service:

- `frontend/`, `backend/`, `ai-service/` — each self-contained with its own build tool
  (npm, Maven, pip/uv) and Dockerfile.
- `infrastructure/` — Docker/database configuration.
- `docs/`, `scripts/`, `.github/workflows/` — shared.
- One root `docker-compose.yml` for local development.

No cross-language monorepo tool (Nx, Bazel, etc.) is introduced; each service uses its
native tooling. CI jobs are scoped per service using path filters.

## Alternatives considered
- **Polyrepo (one repo per service):** clean ownership boundaries, but cross-service
  changes require coordinated PRs and versioning overhead that a small team doesn't need.
- **Monorepo build tool (Nx/Bazel):** powerful caching, but high setup cost and
  unfamiliar to Java/Python tooling for little benefit at this size.

## Consequences
- Atomic changes across services and contracts in a single PR.
- One place for docs, ADRs and progress tracking.
- CI must use path filters to avoid running every pipeline on every change.
- If the team grows significantly, revisit splitting repositories.
