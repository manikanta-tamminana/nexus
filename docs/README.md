# docs

| Folder | Contents |
|---|---|
| [`architecture/`](architecture/) | System design: service boundaries, data flow, multi-tenancy model, diagrams |
| [`adr/`](adr/) | Architecture Decision Records — one file per significant decision |
| [`api/`](api/) | API contracts (OpenAPI specs) for backend and internal AI-service APIs |
| [`runbooks/`](runbooks/) | Operational how-tos: local setup, troubleshooting, recovery |

## Writing an ADR

1. Copy `adr/0000-template.md` to `adr/NNNN-short-title.md` (next free number).
2. Fill in context, decision and consequences. Status starts as **Proposed**.
3. Change status to **Accepted** once agreed; record it in `PROJECT_PROGRESS.md`'s decision log.
4. Never rewrite an accepted ADR — supersede it with a new one.
