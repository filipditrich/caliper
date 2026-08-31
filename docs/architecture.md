# Architecture

**Status:** Target topology and Phase 1 architecture settled

This document records the accepted target topology and provider-enforced constraints. The reduced
Phase 1 module contracts and delivery order are specified separately.

## Settled architecture drivers

- The product replaces the local fitness workspace as the operating environment.
- The initial system represents one athlete and can optimize for his workflow.
- Phase 1 replaces the daily AI-chat loop for planning, provider-grounded discussion, result
  tracking, external handoff, and durable narrative memory. It prefers one complete simple loop over
  exposing the full target model.
- The private product is reachable over authenticated public HTTPS and uses a Vercel-first,
  free-tier-first topology. GCP, Cloudflare, or paid services are added only for a capability,
  durability, security, or quota requirement Vercel cannot satisfy sensibly. It has no
  regional-residency requirement and does not depend on a home server or VPN.
- One owner identity uses a passkey and recovery credential; native installations use paired,
  revocable, device-scoped credentials.
- One encrypted, server-authoritative product record is canonical; the current Markdown workspace
  is migration input and client caches are not parallel write models.
- The product must own exercise-level plans, prescriptions, actual results, subjective feedback,
  goals, constraints, and coaching memory.
- The core model represents strength, running, other endurance/cardio, mobility, and recovery
  without forcing every modality into a strength-set schema.
- Health-signal ingestion is registry-driven and purpose-specific. Technically available but
  undefined signal types are neither retained nor exposed to the assistant.
- The target signal catalogue supports WHOOP's documented member data, Caliper's three HealthKit
  body-composition types and Workout records, athlete-reported readiness and safety observations,
  and product-owned nutrition intake. Phase 1 enables the first three categories and imports
  nutrition guidance as Memory context.
- Intake entries and reusable personal presets are first-class target records for calories,
  macronutrients, and water, but the Nutrition tracker is deferred from Phase 1. It has no
  dependency on a global food database.
- Durable concepts have stable identities and retain material revisions and reasons; source imports
  are immutable evidence rather than values rewritten in place.
- Persistence exposes relational current projections backed by append-only material revisions,
  immutable provider observations, and explicit decision/action records. The system is not fully
  event-sourced.
- Prescriptions and Performance records are separate. Performance references the exact opened plan
  revision; active drafts remain mutable until finalization, and later corrections append material
  revisions.
- Canonical time, quantities, Exercise aliases, and Derived metrics preserve source meaning and
  retain the exact versions used by material coaching decisions.
- Conversation transcripts are history, not the memory model. Each Athlete has one versioned
  Markdown memory document for nuanced narrative context. Goals, constraints, clinician
  instructions, plans, results, intake, and provider observations remain structured canonical
  records.
- The assistant reads relevant Memory document content through a narrow tool and proposes versioned
  Markdown patches. Material or sensitive patches require confirmation; derived summaries and
  low-risk observations may update automatically only with provenance, confidence, and expiry.
  Transcripts are never copied into memory automatically.
- The assistant must discuss the athlete's history using data the product is permitted to process.
- AI processing requires separate revocable consent and receives minimum task-specific context.
  Provider credentials, unsupported signals, and bulk core-record disclosure are forbidden.
- Models do not own canonical thread state, memory, or actions. The backend assembles context,
  exposes typed tools, validates proposals, applies approval policy, and commits deterministic
  commands.
- Each model turn receives bounded recent messages, a product-owned summary, pending approvals, and
  a typed task-specific context pack. Narrow read tools retrieve additional allowlisted domain data
  on demand; no model receives generic database access or a bulk core-record dump.
- Model selection is a versioned task policy. Coaching uses the cheapest evaluated high-quality
  model, low-risk extraction may use a cheaper evaluated model, and fallbacks must satisfy the same
  quality, safety, and data-use policy.
- Material coaching recommendations follow an explicit evidence order and expose their personal
  inputs, freshness, assumptions, and uncertainty.
- The first product is web-based; a native iPhone app follows only after the interaction and visual
  model are understood.
- Caliper becomes an automatic HealthKit synchronization bridge during the web phase, then is
  absorbed and retired when the native iPhone product assumes that responsibility.
- Durable coaching changes require athlete approval, with narrowly pre-approved rules as the only
  exception for live adjustments.
- Durable and external actions persist their proposal, approval or rejection, stale-state check,
  deterministic execution, and outcome. Execution rechecks identity, consent, policy, record
  version, and idempotency.
- Deterministic red-flag and scope rules, tool/context allowlists, typed output validation,
  post-generation checks, and command validation enforce safety outside the model.
- External records are eventually consistent and may be late, corrected, missing, duplicated, or
  deleted.
- Provider disconnection and imported-history deletion are separate actions. Confirmed deletion
  purges sensitive primary, model-cached, and known source-archive data after an undo period.
  Lightweight backup copies have no formal expiry objective.
- Incoming provider notifications and Caliper uploads enter a durable inbox and are processed
  idempotently in background jobs. Scheduled overlap reconciliation repairs missed changes, while
  external publication uses a durable outbox with retry and repair state.
- Offline live-workout support is desirable, not an initial release or replacement requirement.

## Selected free-tier platform

- **Application:** Next.js and Node.js Functions on Vercel Hobby for the web UI, authenticated API,
  provider ingress, bounded background steps, and stateless assistant runtime.
- **Canonical database:** Neon Free PostgreSQL through its pooled connection. Large payloads stay
  outside PostgreSQL; database limits and recovery are explicit upgrade triggers.
- **Identity:** Auth0 Free with passkeys as the primary method and tightly controlled email OTP as
  the required fallback. Product-owned device registration and revocation remain in PostgreSQL.
- **Active objects:** private Vercel Blob for application-encrypted Caliper batches and provider
  payloads, isolated completely from preview deployments.
- **Source archive and backups:** Cloudflare R2 retains all encrypted raw provider payloads until
  explicit deletion and may hold lightweight encrypted database snapshots. Vercel Blob is staging
  rather than the only long-term copy.
- **Durable work:** PostgreSQL inbox/outbox state, Vercel Workflows carrying opaque IDs, and a daily
  Vercel Cron reconciliation sweep. A Cloudflare Cron trigger is added only if a proven use needs
  sub-daily scheduling.
- **Encryption and signing:** AES-256-GCM envelope encryption with versioned keys in sensitive
  production secrets; Vercel KMS is used only for asymmetric device-token signing.
- **AI:** AI SDK 7 and AI Gateway with allowlisted providers and models. Gateway content is
  zero-retention, but each upstream provider's API policy remains a separate eligibility gate
  because Hobby cannot enforce provider-level ZDR.
- **Observability:** payload-free Vercel telemetry plus durable operation, reconciliation, and
  backup state in PostgreSQL. External monitoring waits for a demonstrated need.

Vercel Workflows is a replaceable executor, not a source of truth. Workflow inputs and results carry
opaque identifiers rather than health content. Production health data, credentials, object stores,
and AI access are unavailable to preview deployments, which use synthetic data only.

The operating-cost target is approximately €25 per month, but it is not a hard runtime cap. Paid
changes remain deliberate and observable rather than automatic consequences of a free-tier limit.
This personal project has no formal RPO, RTO, backup schedule, restore-test cadence, or scheduled
key-rotation requirement. It relies initially on Neon recovery plus occasional encrypted R2
snapshots. Envelope keys remain versioned and have a recovery copy outside Vercel, but rotate only
after suspected compromise or an explicit migration.

## Provider-enforced boundaries

The evidence and source links for every constraint below are in
[Integration capability research](./research/integration-capabilities.md).

### WHOOP

- The public member API is a read-only source of profile, body, cycle, recovery, sleep, and
  aggregate workout data.
- Strength Trainer records contain workout aggregates but not exercise, set, repetition, or load
  details.
- There is no supported public fitness-data write path.
- OAuth secrets and rotating refresh tokens require a trusted credential boundary; concurrent
  refresh must be serialized.
- Webhooks are change notifications, may duplicate or fail, and must be paired with reconciliation.

The product therefore cannot delegate its exercise ledger or programming model to WHOOP.
WHOOP initially remains the physiological recorder and publishes activities to Strava outside the
product. A product training session may link to the corresponding WHOOP aggregate, but the workflow
does not require manual Strength AI entry.

### Strava

- The V3 API technically supports activity reads, limited edits, manual creation, structured
  uploads, and webhooks.
- The current API Policy forbids using Strava API data directly or indirectly to operate AI,
  including context, retrieval, embeddings, evaluation, and derived data.
- The policy also forbids combining Strava API data with other customer data for analytics or
  other purposes.
- Strava's own MCP is a separate subscriber-only, read-only supported AI route; current official
  documentation does not authorize embedding it in this product.

Any direct Strava adapter must be isolated from the assistant and cross-source processing. Even a
non-AI publishing/display boundary remains conditional on a terms review.

### Apple HealthKit

- HealthKit is a device-local framework, not a server API. A native supported-device application
  must read the store and relay authorized data.
- Read permission denial is intentionally indistinguishable from an empty result, and authorization
  can be narrowed or revoked outside the app.
- Observer notifications only signal change; anchored queries retrieve additions and deletions.
- Background delivery is coalesced, can be delayed by device lock or the operating system, and is
  eventually consistent rather than realtime.
- Samples carry UUID and provenance; sync identifiers are reliable only for records written by the
  product itself.
- Backend transfer and AI-provider processing require clear, purpose-specific user consent.
- Apple prohibits storing personal health information in iCloud.

A Mac/web experience cannot directly query HealthKit. Any architecture that needs Apple Health data
outside the iPhone must include a native synchronization responsibility and a permitted durable
destination.

## Responsibilities every viable architecture must allocate

These are logical responsibilities, not necessarily deployment units:

1. **Core record:** relational current projections, material revisions, and durable athlete, goal,
   block, week, session, exercise, modality-specific item, result, intake, observation, Memory
   document, decision, and coaching history. Their settled relationships are specified in the
   [domain model](./domain-model.md).
2. **Assistant runtime:** product-owned context assembly, typed tool use, proposal validation,
   approval handling, deterministic commands, and action history using only permitted data.
3. **WHOOP adapter:** OAuth custody, imports, signed webhook handling, reconciliation, provenance,
   and freshness.
4. **HealthKit sync:** Caliper initially owns on-device authorization, observer and anchored
   queries for body-composition and Workout records, local anchors, tombstones, retry, provenance,
   and explicit sync state; the native iPhone product later absorbs the same responsibility.
5. **Strava policy boundary:** an enforceable exclusion from assistant context and cross-source
   analytics unless future authorization changes the contract; optional non-AI behavior requires
   terms review.
6. **Interaction surfaces:** the assistant, planning, insight, and live-workout experiences assigned
   across the chosen clients according to the [product workflows](./workflows.md).
7. **Synchronization:** durable inbox and outbox processing, provider identity/version tracking,
   idempotent jobs, overlap reconciliation, corrections, deletions, freshness, and manual repair.
8. **Safety and approval:** policy enforcement between an AI proposal and any durable or external
   action.
9. **Migration and portability:** one-time import with source evidence and validation reporting,
   followed by documented JSON and human-readable Markdown export.
10. **Signal registry:** explicit enablement, schema, provenance, freshness, consent, and assistant
    eligibility for each supported health-signal type or category.
11. **Disclosure ledger:** the data classes, model provider, purpose, and action associated with
    each external AI-processing disclosure.

The reduced module interfaces and screen ownership used by the first build are specified in the
[Phase 1 architecture](./phase-1-architecture.md).

## Cross-provider invariants

- Preserve the provider, provider record ID, source version when available, source timestamps,
  ingestion time, and deletion state.
- Treat notifications as hints and source fetches as evidence.
- Make imports and external writes idempotent and retryable.
- Expose freshness and partial-data state rather than presenting stale data as current.
- Keep a manual repair path for unmatched or contradictory records.
- Never allow source data to enter assistant context merely because it is technically retrievable;
  policy and consent are separate gates.
- Save the product-owned Performance record before attempting provider matching, publication, or
  manual handoff. Unsupported provider writes remain explicit manual steps rather than simulated
  integrations.

## Architecture documents

- [Phase 1 architecture](./phase-1-architecture.md) defines reduced module interfaces, tools,
  screens, migration, and verification.
- [Delivery plan](./delivery-plan.md) defines implementation sequence, environment isolation,
  cutover, release gates, and pilot.
- [Identity and device trust](./identity-and-device-trust.md), [provider synchronization](./provider-sync.md),
  [Caliper synchronization](./caliper-sync.md), [migration mapping](./migration-mapping.md),
  [assistant contracts](./assistant-contracts.md), and [object storage](./object-storage.md) define
  the implementation-facing Phase 1 contracts.

Detailed native-iPhone responsibilities, optional offline guarantees, direct Strava behavior, and
multi-user architecture remain explicitly deferred beyond Phase 1.
