# Phase 1 architecture

**Status:** Accepted system contracts; implementation remains out of scope

This document narrows the target architecture to the modules and interfaces needed by
[`Phase 1`](./phase-1.md). It does not expose every target-product capability.

## Module map

The monorepo contains a small number of deep modules. Package layout supports these seams but does
not require one package per domain entity.

```mermaid
flowchart LR
    UI[Next.js surfaces] --> Identity
    UI --> Assistant
    UI --> Workout
    UI --> Core[Core record]
    Assistant --> Core
    Assistant --> Memory
    Assistant --> Workout
    Integrations --> Core
    Integrations --> Work[Durable work]
    Work --> Integrations
    Workout --> Core
    Memory --> Core
```

### Identity

Owns owner authentication, authorization context, passkey sessions, Caliper device pairing,
device-scoped credentials, and revocation.

Its interface answers whether a request may perform one named product capability. Callers do not
interpret Auth0 claims or query device rows directly.
The Auth0 surface, relying-party boundary, recovery method, pairing, rotation, and revocation are
defined in [Identity and device trust](./identity-and-device-trust.md).

### Core record

Owns transactions, stable identities, current projections, material revisions, Provider
observations, consent, disclosure records, and deterministic command execution.

Its write interface accepts typed product commands with actor, expected version, and idempotency
key. Its read interfaces are task-oriented projections. It does not expose generic CRUD, arbitrary
SQL, or provider payloads.
Assistant request and Command-proposal envelopes are defined in
[Assistant contracts](./assistant-contracts.md).

### Workout execution

Owns opening an exact plan revision, the one-active-workout invariant, current item and set,
performed-result drafts, timers, Athlete adjustments, review, finalization, and correction.

Its interface operates on workout intent such as open, resume, record, adjust, review, finalize, or
abandon. UI state cannot bypass its lifecycle or safety invariants.

### Memory document

Owns the one versioned Markdown document per Athlete, section reads, proposed patches, visible diffs,
approval requirements, and applied revisions.

Its interface reads named sections and proposes or applies validated patches. It does not present
the document as atomized memory records and does not ingest transcripts automatically.

### Assistant

Owns task policy, context assembly, model routing, narrow tools, structured outputs, safety checks,
Command proposals, streaming, and disclosure records.

Its interface runs one typed Assistant task with authenticated identity, conversation, and consent
context. It cannot commit durable changes directly. Model and provider adapters remain internal and
replaceable.

### Provider integrations

Owns WHOOP OAuth and reconciliation, Caliper ingestion, External-activity matching, raw archive
references, source freshness, and external handoff state.

Each provider adapter translates its published contract into Provider observations and durable
inbox/outbox work. Provider schemas and credentials never leak into domain callers.
The exact resource schedules, freshness, matching, and HealthKit batch behavior are defined in
[Provider synchronization](./provider-sync.md) and
[Caliper synchronization](./caliper-sync.md). Active-object and archive behavior follows
[Object storage](./object-storage.md).

### Durable work

Owns inbox/outbox records, leasing, attempts, idempotency, retry, receipts, and daily reconciliation.

Its interface schedules and advances opaque work identities. Vercel Workflows and Cron are
replaceable executors rather than the source of pending work.

## Phase 1 Assistant tools

Read tools:

- get today's plan and exact revision;
- get recent comparable Performance records;
- get current Coaching constraints;
- get WHOOP recovery and sleep window;
- get body-composition trend;
- get linked WHOOP and HealthKit Workout records;
- get relevant Memory-document section; and
- get source freshness and unresolved integration issues.

Proposal tools:

- propose today's plan adjustment;
- update a confirmable Performance draft;
- propose an in-workout adjustment; and
- propose a Memory-document patch.

There is no generic database, file, shell, provider, arbitrary-search, or direct-mutation tool.

## Screen ownership

| Surface | Primary responsibility |
| --- | --- |
| Assistant | conversation, briefing, contextual tools, and Command proposals |
| Today | readiness, today's plan, active constraints, freshness, and next action |
| Plan | current week, session detail, proposal comparison, and approval |
| Train | pre-workout, External-recorder checklist, live logging, review, and handoff |
| History | completed-session inspection and material correction |
| Settings | Memory-document review, WHOOP/Caliper status, device access, freshness, and the cutover-only Migration review |

Every concern has one primary home. Other surfaces link to it rather than reimplementing its
behavior. Phase 1 has no standalone analytics, Nutrition, Exercise-catalogue, or Sync surface.

## Migration protocol

1. Enumerate and hash every selected fitness-workspace source file.
2. Assign stable import-run and source-record identities.
3. Parse into a staging model without changing the Core record.
4. Produce counts, rejected records, Exercise-alias candidates, and a human-readable diff.
5. Resolve or explicitly accept every blocking ambiguity.
6. Commit the reviewed import idempotently.
7. Retain hashes, source references, parser version, result counts, and the report.
8. Mark the fitness workspace read-only only after product acceptance.

Running the same parser version against identical source hashes produces no duplicates. Changed
inputs create another reviewed import run rather than mutating the prior import invisibly.
The source-by-source field mapping and review surface are defined in
[Migration mapping](./migration-mapping.md).

## Verification contract

### Automated

- domain and module-interface unit tests;
- schema and captured provider-fixture contract tests;
- PostgreSQL transaction, revision, inbox/outbox, and idempotency integration tests;
- browser tests for briefing → plan approval → Train → review → Memory patch;
- migration dry-run, ambiguity, rerun, and duplicate-prevention tests;
- deterministic approval-bypass and stale-version tests;
- Assistant transport-schema, model-eligibility, consent-revision, and disclosure tests;
- deterministic Strava-to-AI exclusion tests;
- sensitive logging, object-lifecycle, and workflow-payload checks;
- preview isolation checks; and
- retry and reconciliation tests.

CI runs type-checking, Oxlint, Oxfmt check, Vitest, and browser tests from a green baseline.
Production provider credentials or health data never enter CI.

### Human

- review the real migration report;
- pair Caliper and confirm automatic HealthKit ingestion;
- connect WHOOP and verify source freshness;
- complete one end-to-end smoke workout; and
- complete the two-week Phase 1 acceptance pilot.

The pilot validates product replacement. It does not replace automated verification.
