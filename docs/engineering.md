# Engineering specification

**Status:** Architecture constraints settled; implementation remains out of scope

This specification carries the reusable greenfield engineering practices from Hub 2027 into the
health and fitness assistant without importing Hub's domain, migration, UI, or deployment rules.

## Repository shape

Use one private Bun workspace and one lockfile. Do not add an orchestration layer until workspace
scripts are demonstrably insufficient.

```text
/
├── apps/
│   ├── web/                    Next.js UI, route handlers, and workflow steps
│   └── strava-publisher/       created only after the isolated publisher is approved
├── packages/
│   ├── domain/                 domain language, invariants, commands, and policies
│   ├── persistence/            PostgreSQL modules and migrations
│   ├── ai/                     context policies, prompts, tools, outputs, and evaluations
│   ├── integrations/           WHOOP, HealthKit-ingest, and object-storage modules
│   └── contracts/              versioned transport and schema contracts
├── docs/
├── package.json
├── bun.lock
├── oxfmt.config.mts
└── oxlint.config.ts
```

Each package must expose a small interface over a deep module. Provider-specific behavior stays
behind an adapter seam only where more than one implementation exists or tests need a real
substitute. Domain code must not import frameworks, databases, model providers, or transport
schemas. Architectural import restrictions belong in Oxlint rather than prose alone.

The initial deep modules and their interfaces are defined in the
[Phase 1 architecture](./phase-1-architecture.md).
Versioned Assistant/command schemas follow [Assistant contracts](./assistant-contracts.md);
provider transports follow [Provider synchronization](./provider-sync.md) and
[Caliper synchronization](./caliper-sync.md).

## Toolchain

Bootstrap from Hub 2027's known-good Oxc configuration and pin the selected versions exactly. The
current reference uses Node 24, Bun workspaces, TypeScript 7, Oxfmt 0.64.0, Oxlint 1.79.0,
matching `@oxlint/plugins`, and `oxlint-tsgolint`.

Keep one root `oxfmt.config.mts` with the Hub house style:

- single quotes, semicolons, trailing commas, and parenthesized arrow parameters;
- tabs with width 2, LF endings, and a 150-character print width;
- deterministic React, external, workspace, alias, and relative import groups; and
- Tailwind-class sorting when Tailwind is selected.

Use one type-aware Oxlint configuration with the built-in TypeScript, React, and JSDoc plugins.
Carry over Hub's generic anti-slop rules, including assertion safety comments, unknown-type
restrictions, widening checks, dictionary checks, and modified complexity capped at 20. Do not copy
Hub's product-specific plugin, restricted imports, modal/motion checks, legacy-library bans, or
generated Hub paths.

Public interfaces use relevant capitalized JSDoc. Inline comments follow the project convention of
lowercase block comments. Type assertions require a nearby `SAFETY:` explanation.

## Verification

The workspace exposes these stable commands:

- `bun format` and `bun format:check`;
- `bun lint` and `bun lint:fix`;
- `bun type-check`;
- `bun test`; and
- `bun gates` for type-check, lint, format-check, and tests.

Start every gate at zero failures and keep it green. Use Husky and lint-staged for formatting and
safe lint fixes before commit. Run the complete `bun gates` suite in CI; unlike the current Hub
workflow, CI must not omit type-checking or tests.

Use Vitest for the Next.js application and pure TypeScript packages unless a concrete tool
incompatibility requires another runner. Tests cross the same package interfaces used by callers.
Do not use module mocking; supply adapters at real seams. Generated files are reproducible,
committed only when required by their tool, excluded deliberately from lint/format, and never edited
by hand.

## Dependency and configuration policy

- Runtime and application dependencies live with the app or package that owns them.
- Shared version contracts use a root workspace catalogue; security fixes use root overrides.
- Toolchain dependencies are exact-pinned and upgraded deliberately.
- Workspace packages expose intentional root and feature subpaths and set `sideEffects: false` when
  true.
- Environment configuration has one typed runtime-validated contract with safe local/test defaults.
  Production secrets never enter preview or local generated files.
- Preview deployments use synthetic databases, object stores, identity configuration, and AI
  credentials. They never branch, copy, or read production health data.

## Documentation ownership

The eventual implementation repository keeps:

- a root `AGENTS.md` for toolchain and architectural invariants;
- an app README for commands, pinned versions, and local setup;
- `CONTEXT.md` for domain language only;
- ADRs for hard-to-reverse trade-offs; and
- dated research notes for volatile provider contracts and free-tier limits.
