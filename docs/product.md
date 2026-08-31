# Product specification

**Status:** Target product and Phase 1 scope settled

## Purpose

Create Filip's primary environment for planning, performing, recording, reviewing, and discussing
personal health and fitness. The assistant should always be able to ground the conversation in the
relevant personal history instead of relying on context manually assembled in a chat.

## Product goal

Replace the local [`fitness`](../../fitness) workspace and the operating workflow currently
spread across Markdown files, chat-based agents, and Whoop/Strava CLI commands.

The finished product must own these jobs:

- maintain the athlete profile, goals, constraints, preferences, history, and coaching memory;
- discuss health and fitness with the relevant personal data available in context;
- design training blocks, weekly plans, sessions, exercises, progressions, and substitutions;
- present the plan in a usable daily and weekly interface;
- guide an active workout, record actual results, and react to changes during the workout;
- reconcile supported external activity records and publish only through permitted boundaries;
- combine permitted product, Whoop, and Apple Health data into personally relevant insights; and
- preserve decisions, unresolved questions, and the reasoning behind material plan changes.

## Phase 1 focus

The first phase replaces the daily chat-based workflow, not every capability in this specification.
It must let the Athlete discuss and adjust the workout plan with the Assistant, use relevant WHOOP
and Apple Health context through narrow tools, track performed results, complete the external
WHOOP/Strava handoff, and retain durable Memory-document context without editing Markdown or moving
Caliper files manually.

Phase 1 should prefer a complete simple daily loop over advanced fields, dashboards, automation, or
configuration. The broader model remains compatible with later capabilities, but optional detail
stays hidden until the workflow needs it. The accepted slice and observable exit criteria are in
the [Phase 1 specification](./phase-1.md).

## Product boundary

This is a training, recovery, and wellbeing product. It may use sleep, recovery, body composition,
nutrition, symptoms, pain, and injury context when they matter to the athlete's goals and training.
It is not a diagnostic system and does not act as medical care.

The core record must represent strength, running, other endurance and cardio, mobility, and recovery
as first-class training modalities. The initial live-workout experience may optimize for strength,
but the domain model must not force other modalities into sets and repetitions.

Athlete-reported symptoms, pain, injury history, and clinician instructions are coaching
constraints. The assistant may reduce, substitute, or stop training and recommend professional
care, but it must not diagnose, prescribe treatment, or reinterpret clinician instructions.

The product is extensible to HealthKit, WHOOP, and athlete-reported signals beyond the initial
body-composition set, but it does not collect every technically available type by default. A signal
or coherent category enters storage and assistant context only after its purpose, semantics,
provenance, freshness, privacy treatment, and explicit authorization are defined.

The target catalogue supports WHOOP profile/body, cycles, recovery, sleep, and workouts; HealthKit
body mass, body-fat percentage, lean mass, and Workout records; athlete-reported energy, soreness,
pain, illness, and perceived effort; and product-owned nutrition intake. Phase 1 enables the first
three categories and imports existing nutrition guidance into the Memory document; Intake entries
enter the catalogue when the deferred Nutrition tracker ships. Enabled signals synchronize
incrementally after their initial history import.

Nutrition tracking is first-class in the target product and deferred from Phase 1. Intake entries
record known calories, protein, carbohydrates,
fat, and water through manual entry or reusable personal presets. The assistant may reason over
totals and habits. Barcode scanning, a global food database, micronutrient tracking, recipe
decomposition, and automatic photo estimation are deferred.

## Target athlete

The initial product is for Filip only. It should optimize for discovering the right personal
workflow without accounts, organizations, tenancy, permissions, generalized onboarding, or other
multi-user constraints. Productization for other athletes is a possible later refactor, not an
initial requirement.

The hosted product is private but reachable over authenticated public HTTPS. It has one owner
identity with a primary passkey, a second independent passkey where possible, and tightly
controlled email-OTP fallback because the selected identity provider does not support passkey-only
accounts. Caliper and future native installations receive revocable, device-scoped credentials
through an authenticated pairing flow.

The personal first version is cost-first: use Vercel for the frontend and other responsibilities it
can satisfy safely on its free personal tier. Add GCP, Cloudflare, or paid infrastructure only when
a defined capability, limit, durability, or security requirement justifies it. Domain and model
usage are the expected unavoidable costs; idle infrastructure should approach zero. Approximately
€25 per month is the preferred operating budget, not a hard cap.

## Target-product surfaces

The first product version is web-based. Its job is to establish the assistant's interaction model,
workflows, and visual language. A native iPhone application follows only after that experience is
understood precisely; its eventual product role is deliberately not predetermined yet.

The product home is assistant-led. Conversation is the command and thinking surface, a dashboard
provides persistent context and insights, and the planner and live workout player are focused modes
entered from that shared product.

The target responsive PWA uses Assistant, Today, Plan, History, and Nutrition as primary
destinations.
Starting or resuming execution opens a focused Train surface. Phone-sized web prioritizes
briefings, conversation, intake capture, and workouts; desktop prioritizes planning, analysis,
repair, and settings. See the [interaction architecture](./interaction.md).

Phase 1 omits the Nutrition and standalone Sync destinations. Its exact navigation and screen
ownership are defined in the [Phase 1 architecture](./phase-1-architecture.md).

One persistent assistant identity spans separate searchable conversations and focused workflows.
Transcripts remain history. Each Athlete has one versioned Markdown memory document for nuanced
preferences, recurring context, coaching patterns, and useful narrative summaries. Goals, coaching
constraints, clinician instructions, plans, performed results, intake entries, and provider
observations remain structured, correctable records rather than prose-only memory.
The assistant reads relevant memory through a narrow tool and proposes versioned Markdown patches
with a visible diff. Material or sensitive changes require confirmation, and conversation
transcripts do not enter memory automatically.
Derived summaries and low-risk observations may update automatically only when their provenance,
confidence, and expiry are recorded; goals, constraints, preferences, clinician instructions, and
other material or sensitive content remain confirmable.

Each turn starts with bounded recent conversation, a product-owned summary, pending approvals, and
a small task-specific context pack. The assistant may then use narrow read tools to retrieve the
specific recovery, training, nutrition, body-composition, plan, or coaching-history data needed for
the task. The product never dumps the whole core record into a prompt or exposes generic database
querying.

The normal product rhythm includes a weekly planning and review workflow, morning readiness
briefings, pre-workout checks, live workouts, and post-workout reviews. Proactive prompts respect
quiet hours and per-prompt controls and never silently alter a durable plan.

This repository's iOS app is the already-built slice-zero capture adapter for three HealthKit
body-composition measurements. During the web-first phase it will evolve only enough to
automatically synchronize those measurements and HealthKit Workout records into the product. The
eventual native iPhone application absorbs that responsibility and retires the standalone bridge.

## External systems

The product must gain access to relevant Apple Health data through a native HealthKit boundary and
must integrate supported Whoop data into the athlete's history and assistant context.

Strava is a hard non-AI boundary. Its current API Policy prohibits using V3 API data to operate AI
and prohibits combining it with other customer data. No Strava-derived record, metric, or output
may enter assistant context or cross-source analytics. Any direct Strava publishing or display
adapter is conditional on a terms review and must remain technically isolated. See
[integration capability research](./research/integration-capabilities.md).

WHOOP remains the external source for supported wearable measurements and activity aggregates.
Apple Health remains the source for authorized HealthKit measurements. The product owns goals,
plans, exercises, exercise-level results, subjective feedback, coaching memory, decisions, and
derived insights.

WHOOP remains the initial physiological recorder and publishes its activity to Strava outside the
product. The product correlates the corresponding WHOOP aggregate with its own detailed training
session and does not require manual Strength AI entry. A future isolated product-to-Strava
publishing adapter may replace WHOOP publication only after terms review and must not return Strava
data to the assistant.

Before execution, the product presents the session's expected external-recording checklist so the
Athlete does not forget to start WHOOP or Apple Watch where applicable, plus the configured
Publication route. After execution,
the product always saves its own detailed Performance record first, then guides the supported
external completion path. It never claims to push exercise results to WHOOP: the public API cannot
do so. Optional generated handoff text may make manual WHOOP entry easier without becoming a
replacement requirement.

Each Training session lists its expected External recorders and exactly one Publication route. The
initial route is WHOOP-to-Strava; simultaneous recorders that could publish duplicate Strava
activities produce a warning. Caliper ingests HealthKit Workout records to verify and link Apple
Watch recording. A post-workout flow may generate optional copy-ready WHOOP Strength AI text and
manual Strava repair data, but product completion never depends on either.

## Canonical record

One product-owned record replaces the collection of operational Markdown files. The current
fitness workspace is imported into that record rather than kept as a permanent parallel source of
truth. The core record is server-authoritative; clients may cache or queue bounded data for
resilience but do not become parallel authorities.

Durable concepts have stable identities. Source imports remain unchanged, while material revisions
to plans, constraints, results, and coaching decisions retain their prior value and reason. The
product presents a simple current view without erasing how it arose.

Migration imports the current profile, plans, sessions, decisions, open threads, nutrition notes,
and body-composition history once. Original files remain as migration evidence, ambiguous or
rejected records appear in a validation report, and the fitness workspace becomes read-only after
cutover. The product exports documented JSON and human-readable Markdown.

Multiple time-bounded goals may coexist, but one current training emphasis and an explicit priority
order govern trade-offs. Safety and coaching constraints remain hard limits, and the assistant
explains when a recommendation advances one goal at another's expense.

Planning follows the optional hierarchy Training goal → Training block → Training week → Training
session, while ad-hoc sessions remain valid. Session planning, execution, provider matching, and
publication use independent state axes. Exercises have stable product identities and meaningful
variants, with modality-specific strength, endurance, mobility, and recovery shapes.

A Performance record references the exact plan revision opened for execution and never overwrites
its Prescriptions. Active performance is an editable draft; completion or abandonment finalizes a
material revision, and later corrections append revisions with reasons. Time, quantities, aliases,
and Derived metrics follow the canonical contracts in the domain model.

Every provider sample remains an immutable observation. Body-composition observations may form a
derived Weigh-in without destructive deduplication. Intake entries snapshot their preset values so
later preset edits never rewrite history. See the [domain model](./domain-model.md) for the settled
relationships and state contracts.

## Assistant authority

The assistant may analyze, draft plans, prepare substitutions, and raise safety warnings without
approval. Weekly or session-plan changes require approval. Mid-workout adjustments require a quick
confirmation unless the athlete has explicitly pre-approved the applicable rule. Permanent changes
to goals, constraints, or clinician instructions always require approval. External publication,
history corrections, and deletion also require confirmation. Diagnosis, treatment, unofficial
provider APIs, Strava data in AI context, hidden uncertainty, and silent durable changes are always
forbidden.

A durable or external action moves through an explicit proposal, approval or rejection, stale-state
check, deterministic execution, and recorded outcome. Approval shows the exact effect and rechecks
identity, consent, policy, and the expected record version immediately before execution.

Safety is enforced outside the model through deterministic scope and red-flag checks, context and
tool allowlists, typed output validation, post-generation checks, and command validation. High-risk
or disallowed medical requests receive fixed escalation guidance and no mutating tools.

## Availability

Offline-capable live workouts are desirable but are not a condition of the web-first product or of
replacing the fitness workspace. If supported, an opened plan, cues, set logging, timers, prepared
substitutions, and completion should survive a transient outage while AI and provider sync degrade
visibly.

## Data use and lifecycle

Connecting HealthKit or WHOOP does not authorize AI processing. The product obtains separate,
revocable consent and sends only the minimum task-specific assistant context to an approved model
provider. Credentials, unsupported signals, and the whole core record are never placed in prompts.
The product records which data classes and provider processed each assistant action.

Core records, conversations, and imported evidence remain until explicitly deleted. Disconnecting
a provider stops future synchronization and separately asks whether prior imports should remain.
Deletion provides a short undo period, then purges sensitive content from primary storage and model
caches. Lightweight encrypted backups are best effort rather than governed by a formal recovery
objective; only a non-sensitive tombstone may remain to prevent accidental re-import.

Original WHOOP responses, Caliper uploads, and other provider transport payloads remain as encrypted
source evidence until explicitly deleted. Normalized observations reference their payload hash and
archive location.

Hard coaching constraints and clinician instructions outrank all other evidence. Current
athlete-specific evidence and accepted decisions outrank general guidance. Material recommendations
show the personal facts and assumptions that drove them, including freshness and missing-data
limits. The assistant distinguishes observation from inference, labels uncertainty, and chooses the
conservative action when safety is unclear.

## Current exclusions

- Initial multi-user product concerns
- Treating Caliper's narrow UI or current JSON export as the target product architecture
- Diagnosis, treatment, or replacement of qualified medical care
- A global food catalogue, barcode scanner, micronutrient tracker, recipe engine, or automatic
  meal-photo estimator

Deployment, authentication, persistence, runtime, and synchronization are specified in the
[architecture](./architecture.md), accepted ADRs, and Phase 1 contracts.

## Replacement outcome

The product has replaced the local fitness workspace only when a normal week requires no Markdown
editing, folder-based agent invocation, manual Whoop/Strava CLI use, external-ID reconciliation, or
manual Caliper JSON transfer. Source applications remain only where they are genuinely required to
capture or publish data.
