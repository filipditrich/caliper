# Phase 1 delivery plan

**Status:** Accepted sequencing and release contract; implementation remains out of scope

## Delivery principle

Every slice ends in a usable vertical path with green verification gates. Infrastructure exists
only to support the next product behavior; no disconnected platform phase precedes the daily loop.

## Slice 0: foundation

Deliver:

- Bun/TypeScript monorepo and Hub-derived Oxc/Vitest gates;
- isolated local, preview, and production configuration;
- Auth0 owner identity and recovery path;
- Caliper pairing, device rotation, and revocation;
- Neon schema and migrations;
- private Vercel Blob, R2 archive access, and encryption primitives; and
- representative synthetic fixtures.

Exit when the owner can authenticate against an empty synthetic Core record and all CI gates pass.
Identity work follows [Identity and device trust](./identity-and-device-trust.md).

## Slice 1: Core record and migration

Deliver:

- Athlete, goal, constraint, plan, session, Exercise, Performance, and Memory-document records;
- current projections and material revisions;
- one-time staged fitness-workspace importer;
- migration report and Exercise-alias review;
- basic Plan and History reads; and
- Memory-document inspection and revision.

Exit when an idempotent reviewed import reproduces the current profile, plan, history, decisions,
open context, and body-composition record without duplicate identities.
The importer follows [Migration mapping](./migration-mapping.md).

## Slice 2: provider-grounded context

Deliver:

- WHOOP connection, refresh-token custody, webhook inbox, import, reconciliation, and freshness;
- Caliper device pairing and automatic body-composition/HealthKit Workout ingestion;
- immutable Provider observations and encrypted raw archive;
- External-activity matching and repair state; and
- contextual freshness on Today and Settings.

Exit when current WHOOP and HealthKit facts arrive without CLI or manual Caliper transfer and a
missed/duplicated notification is repaired idempotently.
This slice includes the cross-repository Caliper changes in
[Caliper synchronization](./caliper-sync.md), the schedules in
[Provider synchronization](./provider-sync.md), and the archive pipeline in
[Object storage](./object-storage.md).

## Slice 3: read-only Assistant

Deliver:

- conversation persistence and streaming;
- bounded recent context and product-owned summaries;
- task-specific context packs;
- narrow Phase 1 read tools;
- model routing, disclosure records, and safety checks;
- morning/on-demand briefing; and
- source/freshness presentation.

Exit when the Athlete can conduct the current daily provider-grounded discussion without an
external AI chat and the Assistant cannot mutate the Core record.
Real health prompts remain blocked until ADR 0021's dated provider/model eligibility gate and the
separate AI-processing consent pass.

## Slice 4: proposals and approvals

Deliver:

- plan-adjustment and Memory-patch proposals;
- deterministic previews;
- approval/rejection/stale/execution/outcome lifecycle;
- version and idempotency checks; and
- no pre-approved Assistant rules in Phase 1.

Exit when an Assistant-proposed plan change and Memory patch can be reviewed, applied once, rejected,
or made stale without direct model mutation.

## Slice 5: Train and review

Deliver:

- pre-workout material-change and External-recorder checklist;
- one active resumable Performance record;
- strength-first logging, basic other-modality results, timer, notes, pain, and Athlete adjustments;
- conversational Performance-draft capture;
- reviewing, finalization, correction, and basic History; and
- post-workout plan-versus-actual and Memory/progression proposals.

Exit when one real session can move from confirmed plan through completed product-owned history
without Markdown or chat-based result recording.

## Slice 6: external handoff and pilot

Deliver:

- WHOOP aggregate matching;
- optional copy-ready WHOOP Strength AI handoff;
- WHOOP-to-Strava Publication-route checklist and manual repair help;
- persistent unresolved handoff state;
- production smoke checklist; and
- pilot feedback capture.

Exit when the two-week Phase 1 acceptance criteria in [`phase-1.md`](./phase-1.md) pass.

## Environment contract

| Environment | Data and credentials |
| --- | --- |
| Local | synthetic fixtures and non-production keys only |
| Vercel preview | isolated synthetic Neon/Auth0/Blob resources and non-billable/test model access |
| Production | the only real health data, provider credentials, Caliper devices, source archive, and billable AI access |

Preview creation fails closed if isolated resources are unavailable. No environment falls back to
production credentials or data.

## Cutover

1. Run and review migration dry runs.
2. Pass all automated release gates.
3. Complete one production end-to-end smoke workout.
4. Run the reviewed final import.
5. Freeze the fitness workspace as a read-only archive.
6. Begin the two-week acceptance pilot.

There is no normal dual-write period. If a blocking failure requires rollback, export new
product-owned records to documented JSON and Markdown before temporarily reopening the workspace.

## Release gates

- complete CI gates;
- dated provider/model eligibility review and matching consent revision;
- reviewed migration report and alias decisions;
- verified local/preview/production isolation;
- verified production Blob disconnection from previews and successful Blob-to-R2 archive/deletion;
- measured Neon, Blob, R2, and representative payload capacity against documented upgrade triggers;
- working owner recovery and Caliper revocation;
- successful WHOOP and HealthKit sync plus resource-specific retry/reconciliation;
- deterministic approval, safety, stale-state, and idempotency checks;
- deterministic Strava-to-AI exclusion;
- no health content in logs, workflow payloads, routes, notifications, or previews;
- current encrypted R2 source archive; and
- one successful real smoke workout.

## Docs-ready terminal condition

Discovery is complete when:

- every Phase 1 decision is accepted;
- product, Phase 1, domain, workflow, interaction, engineering, architecture, migration,
  verification, and delivery documents agree;
- ADRs explain every qualifying hard-to-reverse trade-off;
- volatile platform and integration facts are dated and sourced;
- later-product uncertainty is explicitly deferred rather than silently assumed; and
- a final contradiction and missing-branch audit finds no material blocker.

Filip provided final shared-understanding confirmation on 2026-08-31. The docs-ready condition is
met; implementation remains a separately scoped next phase.
