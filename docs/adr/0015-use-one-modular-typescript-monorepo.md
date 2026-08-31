# Use one modular TypeScript monorepo

The web application, domain, persistence, AI policy, integration, and transport-contract modules
will live in one Bun workspace, with a separate deployment created only for an approved isolated
Strava publisher. This preserves locality and atomic changes without introducing microservice
coordination before the personal product needs it. The repository adopts Hub 2027's portable
greenfield discipline—strict TypeScript, pinned Oxlint/Oxfmt, generic anti-slop rules, Vitest, and a
zero-failure gate—while excluding Hub-specific product, migration, and framework rules.

Identity, Core record, Workout execution, Memory document, Assistant, Provider integrations, and
Durable work are deep modules whose interfaces expose use cases and invariants rather than tables
or generic CRUD. Package boundaries support these seams without forcing one package per entity.
