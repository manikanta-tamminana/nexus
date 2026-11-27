# frontend

Web client for NEXUS.

**Planned stack:** React, TypeScript (strict), Vite, Tailwind CSS, TanStack Query, Vitest + Testing Library, ESLint + Prettier.

**Responsibilities**
- All user-facing UI (projects, tasks, sprints, documents, AI assistant, analytics).
- Talks **only** to the backend (`/api/v1`, WebSocket). Never calls the AI service directly.
- Holds no secrets — only `VITE_`-prefixed variables are exposed to the browser.

**Status:** ⏳ Not scaffolded yet — planned for milestone **M3**.
