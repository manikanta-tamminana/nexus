# backend

Main API and system of record for NEXUS.

**Planned stack:** Java 21, Spring Boot 3.x, Spring Security, Spring Data JPA, Flyway, Maven (with Maven Wrapper), JUnit 5 + Testcontainers.

**Responsibilities**
- The only public API (`/api/v1/...`) and WebSocket endpoint.
- Authentication, authorization and tenant isolation.
- Business logic for projects, tasks, sprints, documents, GitHub integration, analytics.
- Owns the database schema and all Flyway migrations.
- Calls the internal AI service on behalf of authenticated users.

**Status:** ⏳ Not scaffolded yet — planned for milestone **M2**.

> Note: ensure `JAVA_HOME` points to JDK 21 before building (Homebrew Maven otherwise uses its bundled newer JDK).
