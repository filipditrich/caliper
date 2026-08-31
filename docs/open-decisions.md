# Open decisions

The product is being resolved as a design tree. Questions appear here only when their prerequisites
are settled. Recommendations are proposals, not accepted decisions.

## Round 1: product operating model

**Status:** Accepted on 2026-08-30

- The product covers training, recovery, and wellbeing context without diagnosing or acting as
  medical care.
- The assistant is the product home; dashboard, planner, and live workout are focused modes.
- One product-owned core record replaces the current fitness workspace and imports its history.
- WHOOP and HealthKit provide permitted source data; Strava remains behind a hard non-AI boundary.
- Durable coaching changes require approval, except for explicitly pre-approved live rules.
- The first version is web-based; native iPhone work waits until the experience is understood.
- Replacement means a normal week no longer requires Markdown, folder agents, manual CLIs,
  external-ID reconciliation, or manual Caliper JSON transfer.

## Round 2: product and domain semantics

**Status:** Accepted on 2026-08-30

Accepted through the clarified Q22–Q24 decisions below. Q21 is desirable rather than a release or
replacement condition.

❓ **Q8** - **Training modalities**: Which training types must the product understand as first-class
plans and completed sessions? The current history includes strength training, running, incline
walking/cardio, and recovery work; mobility can appear inside or outside another session.

➡️ Support strength, running, other endurance/cardio, mobility, and recovery sessions in the core
model from the start. Optimize the first live-workout interaction for structured strength work,
without forcing cardio results into a strength-set shape.

---

❓ **Q9** - **Health-signal scope**: Should the product ingest every authorized WHOOP/HealthKit type,
or only signals with a defined coaching use?

➡️ Start with a deliberately useful set: WHOOP recovery, sleep, HR/HRV, strain, and workout
aggregates; HealthKit body mass, body-fat percentage, and lean mass; plus athlete-reported energy,
soreness, pain, illness, and perceived effort. Add another signal only when its product use,
freshness semantics, and privacy treatment are defined.

---

❓ **Q10** - **Nutrition role**: The current workspace contains nutrition guidance. Should this
product become a food diary and calorie/macro tracker, or use nutrition only as coaching context?

➡️ Include nutrition goals, preferences, constraints, habits, and conversational guidance, but do
not build meal logging or calorie/macro accounting into the first product. That is a separate deep
product and can be added later if the coaching workflow proves it necessary.

**Superseded scope note:** Q23 later accepted first-class Intake entries for the target product.
Round 14 then explicitly deferred that tracker from Phase 1, which imports nutrition guidance into
the Memory document only.

---

❓ **Q11** - **Medical and safety boundary**: May the product store symptoms, injury history, pain,
and clinician instructions even though it does not diagnose? What should it do when the available
data suggests risk?

➡️ Store athlete-supplied symptoms, injury constraints, pain reports, and clinician instructions as
coaching constraints. The assistant may reduce, substitute, or stop training and recommend
professional care; it must not identify a condition, prescribe treatment, reinterpret clinician
instructions, or present probabilistic diagnosis as guidance.

---

❓ **Q12** - **Competing goals**: How should the product behave when goals conflict—for example,
improving strength while prioritizing a race, losing weight without harming recovery, or preserving
a knee constraint while chasing weekly volume?

➡️ Allow multiple time-bounded goals, but require one current training emphasis and an explicit
priority order. Treat safety and athlete constraints as hard limits. The assistant must explain the
trade-off whenever a recommendation advances one goal at another's expense.

---

❓ **Q13** - **Daily rhythm and proactivity**: Which recurring interactions should the assistant
initiate rather than wait to be asked for?

➡️ Make the normal rhythm: weekly planning/review, morning readiness briefing, pre-workout check,
live workout, and post-workout review. Allow scheduled or material-data-change prompts, with quiet
hours and per-prompt controls; never create an unscheduled durable plan change merely because new
data arrived.

---

❓ **Q14** - **Conversation and memory**: Should this be one endless chat, separate task threads, or
a persistent assistant shared across focused conversations? When does something said in chat become
durable coaching memory?

➡️ Use one persistent assistant identity across separate, searchable conversations and focused
workflows. Keep transcripts as history, but store durable facts, preferences, constraints,
decisions, and observations as structured records. The assistant should show proposed durable-memory
changes and allow correction instead of silently treating every sentence as truth.

**Superseded storage note:** Q53 later selected one versioned Markdown Memory document for narrative
context. Operational facts, goals, constraints, plans, results, and observations remain structured.

---

❓ **Q15** - **Core-record history**: Should edits replace old values, or must the system retain how
plans, constraints, and results changed over time?

➡️ Give every durable concept a stable identity, retain source imports unchanged, and preserve
material revisions and their reason. Present a simple current view, but never erase the prior plan,
mid-workout adjustment, correction, or coaching decision that explains how the current state arose.

---

❓ **Q16** - **Migration and portability**: What should happen to the current profile, plans,
sessions, decisions, open threads, nutrition notes, and body-composition history when the product
takes over?

➡️ Import all of them once, retain the original files as migration evidence, produce a validation
report for ambiguous or rejected records, and make the fitness folder read-only afterward. The new
product should export its core record in documented JSON plus human-readable Markdown so it never
becomes the only way to access the history.

---

❓ **Q17** - **HealthKit during web-first**: A web app cannot read HealthKit, while full replacement
forbids manual Caliper JSON transfer. Should Caliper gain automatic sync before the native iPhone
product, should manual transfer remain temporarily, or should Apple Health be excluded from the web
milestone?

➡️ Evolve Caliper only enough to become an automatic, consented HealthKit-to-product sync bridge for
the web phase. When the full iPhone product exists, absorb that responsibility and retire the
standalone bridge. This preserves web-first sequencing without normalizing a permanent manual step.

---

❓ **Q18** - **WHOOP and Strava operating behavior**: WHOOP cannot accept exercise-level writes, and
Strava data cannot enter the assistant. Which remnants of the current publication workflow should
remain?

➡️ Make the product the only detailed exercise/set ledger and stop requiring the manual WHOOP
Strength AI paste. Continue letting WHOOP record physiological activity and publish to Strava
outside the product. Until a terms review approves an isolated adapter, the product should neither
read nor modify Strava; if later approved, the adapter may publish/display without returning Strava
data to the assistant.

---

❓ **Q19** - **Conflicts, corrections, and freshness**: What should happen when a source changes late,
two records appear to describe the same workout, or product and provider facts disagree?

➡️ Preserve both records and provenance, link rather than flatten them, show last-sync and stale or
partial state, and provide a manual repair path. Source corrections should create a new imported
version or tombstone; they must not silently rewrite product-owned exercise results or coaching
decisions.

---

❓ **Q20** - **Action permission matrix**: Which actions may happen autonomously, which need
confirmation, and which are always forbidden?

➡️ Autonomous: read permitted data, analyze, draft, explain, remind, and raise safety warnings.
Confirm: create or alter scheduled plans, accept live substitutions outside a pre-approved rule,
publish externally, correct history, or delete data. Always forbidden: diagnosis/treatment,
unofficial provider APIs, placing Strava data in AI context, hiding uncertainty, or changing goals,
constraints, or clinician instructions without explicit approval.

---

❓ **Q21** - **Web workout resilience**: Must the web-first live workout remain usable when the
network or AI provider is temporarily unavailable?

➡️ Yes. Once a workout is opened, the plan, cues, set logging, timers, substitutions already
prepared, and completion must survive a transient outage. AI suggestions and provider sync may
degrade visibly and resume later; losing the workout record is unacceptable.

## Round 2 clarifications

❓ **Q22** - **Health-signal inclusion policy**: “Get all signals ideally” can mean either collecting
every authorized HealthKit and WHOOP type into a raw vault, or making the product extensible to all
signals while synchronizing only types with defined units, provenance, freshness, privacy, and
coaching behavior. HealthKit includes highly sensitive categories and records the product may never
use. Should unsupported data be collected anyway?

➡️ Do not build an indiscriminate health-data lake. Maintain a catalogue of available signals and
make the ingestion system extensible, but enable each signal or coherent category only after its
contract and purpose are defined and the athlete explicitly authorizes it. “All” should mean no
artificial three-metric product limit, not collect-everything-by-default. Unsupported signals stay
outside storage and assistant context.

---

❓ **Q23** - **Nutrition tracker depth**: You want calorie and water intake tracking with manual
entry and reusable presets such as common lunches. Does the initial product track only calories and
water, calories plus macronutrients, or individual foods/meals with a nutrient database, barcode
lookup, recipes, and serving conversions?

➡️ Make meals and intake entries first-class, with manual calorie, protein, carbohydrate, fat, and
water values plus reusable personal presets. Allow the assistant to reason over those totals and
habits. Defer barcode scanning, a global food database, micronutrients, recipe decomposition, and
automatic photo estimation until the personal workflow proves which are necessary.

---

❓ **Q24** - **WHOOP and Strava output**: “Track to WHOOP and Strava too” cannot be one symmetric
write path. WHOOP exposes no supported workout, exercise, or set writes. Strava can accept uploads,
but a direct adapter must be isolated from AI, pass a terms review, and avoid duplicates from
WHOOP's existing Strava publication. Which outcome do you want?

➡️ Initially, WHOOP remains the physiological recorder and publishes its activity to Strava outside
the product. The product owns detailed exercise results and links the corresponding WHOOP aggregate
without requiring a Strength AI paste. Later, if terms review approves it, an isolated product
adapter may replace WHOOP-to-Strava publication; it must never return Strava data to the assistant.
Do not preserve manual WHOOP entry as a required workflow because no supported API can automate it.

**Status:** Accepted on 2026-08-30

## Round 3: data and operating foundations

**Status:** Accepted on 2026-08-31

❓ **Q25** - **Initial signal catalogue and history depth**: The architecture can add purpose-defined
signals later, but the web-first replacement still needs a concrete initial catalogue. Should it
import all available history for enabled signals, or only a recent window?

➡️ The target signal catalogue supports: WHOOP profile/body, cycles, recovery, sleep, and workouts;
HealthKit body mass, body-fat percentage, lean mass, and later purpose-defined types;
athlete-reported energy, soreness, pain, illness, and effort; and product-owned nutrition intake.
Import all available history when a category is enabled and continue incrementally. Round 14
restricts Phase 1 to WHOOP, the accepted HealthKit body/Workout types, athlete-reported signals, and
nutrition guidance imported into Memory; structured Intake entries remain deferred.

---

❓ **Q26** - **Canonical data authority and operating topology**: Should the core record be
server-authoritative, local-first with synchronization, or local-only? Web access, WHOOP webhooks
and OAuth secrets, automatic Caliper transfer, and later iPhone access all need a trusted
coordination point.

➡️ Use an encrypted server-authoritative core record. Web and future native clients use the same
backend and may keep bounded caches or pending writes for resilience, but they are not parallel
authorities. A local-only system cannot satisfy the agreed integrations, while a full local-first
conflict model adds complexity without a multi-device offline requirement.

---

❓ **Q27** - **AI-provider disclosure and consent**: HealthKit authorization and WHOOP connection do
not by themselves authorize sending those records to a model provider. What may leave the trusted
product boundary for assistant reasoning?

➡️ Require separate, revocable consent for AI processing. Send only the minimum task-specific
assistant context, never the whole record or unsupported raw signals. Use providers that contract
not to train on the data and offer the shortest practical retention; keep credentials and direct
provider identifiers out of prompts. Record which data classes and provider processed each
assistant action.

---

❓ **Q28** - **Retention, disconnection, and deletion**: How long should core records, imported
provider versions, conversations, model traces, and backups remain? Does disconnecting a provider
also erase its history?

➡️ Retain the core record, conversations, and imported evidence until explicitly deleted.
Disconnecting stops future synchronization but asks separately whether to retain or delete prior
imports. Explicit deletion gets a short undo window, then purges sensitive content from primary
storage, model caches, and known source archives. Lightweight backup copies are best effort rather
than governed by a formal expiry objective. Keep only a non-sensitive tombstone when required to
prevent accidental re-import.

---

❓ **Q29** - **Coaching evidence and uncertainty**: How should the assistant choose between athlete
constraints, current personal data, prior coaching decisions, established training guidance, and
its general model knowledge?

➡️ Hard coaching constraints and clinician instructions come first, followed by current
athlete-specific evidence and accepted decisions, then established general guidance. Material
recommendations show the personal facts and assumptions that drove them, including freshness or
missing-data limitations. The assistant must label uncertainty, distinguish observation from
inference, and choose the conservative action when safety is unclear.

## Round 4: architecture shape

**Status:** Accepted on 2026-08-31

❓ **Q30** - **Deployment posture and data region**: Should the server-authoritative product run on
managed cloud infrastructure, a self-hosted server, or a private home/VPN deployment? Must health
data remain in a specific region?

➡️ Use familiar managed infrastructure such as Vercel or GCP, exposed through authenticated public
HTTPS so Caliper and future iPhone clients work away from home. Keep the application private to the
sole owner, but do not make availability depend on a home server or VPN. No regional-residency
requirement applies.

---

❓ **Q31** - **Owner identity and device trust**: With no multi-user product, how should the web app,
Caliper, and future native clients prove they belong to the athlete?

➡️ Create one owner identity with a passkey as the primary web sign-in and a separately stored
recovery credential. Pair Caliper and later native installations through a one-time authenticated
flow that issues revocable, device-scoped tokens. Do not build registration, invitations, roles, or
organization membership.

---

❓ **Q32** - **Core persistence and history strategy**: Should the canonical record use ordinary
mutable rows, full event sourcing, or a relational current view backed by explicit revisions?

➡️ Use relational current projections plus append-only material revisions, immutable provider
observations, and explicit decision/action records. Keep original provider payloads separately when
needed for evidence. Do not event-source the entire system: the domain needs explainable history,
but not the operational and migration burden of reconstructing every current view from events.

---

❓ **Q33** - **Assistant runtime authority**: Should provider-hosted conversation threads or an
autonomous agent own state and actions, or should the product control context, memory, tools, and
commits?

➡️ Keep models stateless from the product's perspective. The backend assembles permitted context
from the core record, exposes typed tools, validates model proposals, applies the approval policy,
and commits deterministic commands. Provider thread state may optimize a request but is never
canonical. Record proposals, approvals, tool calls, outcomes, and model/provider identity.

---

❓ **Q34** - **Integration execution and reconciliation**: Should provider webhooks and Caliper
uploads update core records synchronously, or enter a durable asynchronous pipeline?

➡️ Accept changes into a durable inbox, acknowledge quickly, and process them idempotently in
background jobs. Append provider versions, update normalized projections, and reconcile with
scheduled overlap windows. Route external publication through an outbox with retry and repair
state. Never make webhook delivery or one client request the only copy of pending work.

## Round 5: production cloud boundary

**Status:** Accepted on 2026-08-31

❓ **Q35** - **Production platform boundary**: Should sensitive production rendering, APIs, AI
context assembly, storage, queues, keys, and telemetry stay inside one GCP boundary, or should
Vercel host the production web experience while GCP owns the canonical backend?

➡️ Use a Vercel-first, free-tier-first production topology. Host the frontend and every responsibility
Vercel can satisfy safely and durably on its personal tier; add GCP, Cloudflare, or paid services
only when a concrete capability or quota requires them. Keep previews synthetic and isolated from
production health data. The cost constraint outweighs the cleaner single-cloud boundary for this
personal product.

## Round 6: concrete free-tier services

**Status:** Accepted on 2026-08-31

❓ **Q36** - **Canonical database**: Which serverless relational service should hold current
projections, revisions, provider observations, inbox/outbox state, devices, and conversations?

➡️ Use Neon Free PostgreSQL through its pooled Vercel connection. Keep large encrypted provider
payloads outside PostgreSQL and store hashes and object references. Upgrade Neon only when actual
storage, compute, transfer, or recovery limits become a problem.

---

❓ **Q37** - **Authentication provider**: Should the project use managed Auth0 passkeys or own
authentication through Better Auth?

➡️ Use Auth0 Free for passkey-first web and later native authentication, with two independent
passkeys and a tightly controlled email-OTP fallback because Auth0 does not support literal
passkey-only authentication. Keep device registration and revocation in the product database.
Self-hosting Better Auth saves one vendor but makes this personal project own WebAuthn security,
recovery, rate limiting, and patching.

---

❓ **Q38** - **Object storage and independent backups**: Should active encrypted imports and backups
share Vercel Blob, or should backups leave the Vercel account?

➡️ Use private Vercel Blob for active encrypted Caliper batches and provider payloads. Store bounded
encrypted backup chains in Cloudflare R2 from the start so loss or lockout of the Vercel account
does not remove both production and recovery copies. Both begin within useful free allowances.

---

❓ **Q39** - **Durable work on the free tier**: How should webhook work, retries, reconciliation, and
scheduled briefings run without paid always-on workers?

➡️ Keep canonical work state in the PostgreSQL inbox/outbox, start Vercel Workflows with opaque IDs,
and use one daily Vercel Cron sweep to restart missed work and reconcile providers. Add a tiny
Cloudflare Worker Cron only if a proven workflow needs sub-daily scheduling. Never put health
payloads in workflow inputs or step results. Accept Workflows' current GA-status ambiguity only
because PostgreSQL remains canonical and the executor can be replaced.

---

❓ **Q40** - **Encryption and signing keys**: Is application-managed encryption acceptable until a
dedicated cloud KMS is justified?

➡️ Encrypt sensitive record groups and blobs with AES-256-GCM and versioned envelope keys stored as
non-readable Vercel production secrets, with offline recovery copies and no production keys in
previews. Use Vercel KMS only for asymmetric device-token signing. Introduce GCP KMS if key-use
auditing, independent key administration, or commercial scale later requires it.

---

❓ **Q41** - **AI execution and routing**: Should the Vercel-hosted assistant call providers directly
or use Vercel AI SDK and AI Gateway?

➡️ Use AI SDK 7 with AI Gateway, allowlisted providers/models, minimized derived context, and no
provider-hosted memory. Gateway retains no prompt/output content by default, but Hobby cannot
enforce downstream provider ZDR, so every enabled provider still needs acceptable API data-use
terms. Keep a direct-provider adapter available if Gateway terms or capabilities become unsuitable.

---

❓ **Q42** - **Operational observability**: Is external monitoring needed initially?

➡️ Start with payload-free Vercel runtime logs, Vercel usage dashboards, and durable operation,
reconciliation, and backup status in Neon and the private product UI. Add scrubbed external alerts
only after a real monitoring need appears; never export prompts, responses, health values, or tool
payloads by default.

## Round 7: operating limits and codebase boundaries

**Status:** Accepted on 2026-08-31

❓ **Q43** - **Budget and upgrade policy**: “As free as possible” still needs an explicit threshold
for AI use and service upgrades. May the system spend automatically after a free allowance is
exhausted?

➡️ Keep total operating cost around €25/month where practical, without a hard cutoff that interrupts
the product. Track service and model spend, surface when the monthly trend exceeds the preference,
and review recurring paid services deliberately. Free tiers remain preferred, but quality and
reliability may justify exceeding the target.

---

❓ **Q44** - **Codebase and deployment shape**: Should the product use separate service repositories,
microservices, or one modular application?

➡️ Use one TypeScript monorepo with a modular Next.js application deployed to Vercel and packages
for domain logic, persistence, AI policies, provider adapters, and shared contracts. Keep workflow
steps in the same deployment initially. Create a separate restricted Vercel project only if the
optional Strava publisher is approved, because its non-AI isolation is a real security boundary.

---

❓ **Q45** - **Backup and recovery objectives**: How much product-owned history may be lost, and how
quickly must the personal product recover?

➡️ Set no formal RPO, RTO, backup schedule, or restore-test cadence for the personal product. Use
Neon's included recovery and make occasional encrypted R2 snapshots, especially before migrations
or risky changes. Improve this only if losing the accumulated product-owned history becomes worth
the operational cost.

---

❓ **Q46** - **Encryption-key lifecycle**: How should application-held envelope keys rotate and
survive account loss?

➡️ Keep ciphertext versioned and retain a recovery copy of the application envelope key outside
Vercel, such as in the owner's password manager. Do not impose scheduled rotation or a formal key
ceremony. Rotate after suspected compromise or an explicit migration and retain old versions while
dependent encrypted data still exists.

---

❓ **Q47** - **Raw payload retention**: Must every original WHOOP response and Caliper upload remain
forever, or may validated normalized observations become the durable evidence?

➡️ Keep immutable normalized provider observations and every original encrypted WHOOP response,
Caliper upload, and other provider payload until explicit deletion. Store long-term raw archives in
R2 and retain identity, provenance, source version, timestamps, payload hash, and archive reference
in PostgreSQL. Vercel Blob may remain a transient ingest surface.

## Round 8: assistant execution policy

**Status:** Accepted on 2026-08-31 through the Q53 clarification

❓ **Q48** - **Model routing and fallback**: Should one model handle every assistant task, or should
the product select evaluated models by task and cost?

➡️ Use a versioned task policy rather than one global model. Evaluate Claude Sonnet 4.6 and GPT-5.4
for coaching, planning, and safety-sensitive explanation, and Gemini 3.6 Flash for low-risk intent
routing and structured extraction. Select the cheapest model that passes task-specific quality and
safety evaluations. Permit fallback only to another evaluated model with the same data-use
eligibility and record the actual provider/model.

---

❓ **Q49** - **Conversation context assembly**: How should a persistent conversation reach the model
without uploading the whole transcript or core record?

➡️ Assemble every turn from the current message, a bounded recent-message window, a product-owned
conversation summary, pending approvals, and a typed task-specific context pack queried from the
core record. Allow narrow typed tools to retrieve additional recovery, training, nutrition,
body-composition, plan, or coaching-history data as needed; never expose generic SQL or dump all
records into the initial prompt. Add semantic embeddings only later for long free-form notes if
measured retrieval quality requires them.

---

❓ **Q50** - **Durable-memory acceptance**: Which model-proposed memories may become canonical
without another confirmation?

➡️ Require confirmation for goals, coaching constraints, clinician instructions, stable
preferences, identity facts, and corrections to prior history. Allow explicitly labelled derived
summaries and low-risk observations to update automatically when they retain provenance,
confidence, validity dates, and expiry. The model creates memory proposals, never writes canonical
memory directly.

---

❓ **Q51** - **Approval state machine**: What exact lifecycle separates a model proposal from a
durable or external action?

➡️ Persist `proposed → awaiting approval → approved | rejected | stale → executing → succeeded |
failed`, with actor, reason, expected record version, expiry, idempotency key, and deterministic
preview. Approval rechecks identity, consent, policy, and stale-state preconditions immediately
before execution. Pre-approved live rules skip another prompt but still create the same audit
record.

---

❓ **Q52** - **Safety enforcement**: May safety remain prompt guidance, or must the product enforce
it outside the model?

➡️ Use deterministic pre-inference red-flag and scope rules, context/tool allowlists, typed output
validation, post-generation checks, and command validation. High-risk or disallowed medical
requests receive a fixed escalation response and no mutating tools. A model may add nuance but is
never the only safety control.

## Round 8 memory clarification

❓ **Q53** - **Memory document boundary**: By “durable memory like `memory.md`,” do you want one raw
human-readable document per athlete instead of atomized database memory records? If so, which facts
still belong in the structured core record?

➡️ Keep one versioned Markdown **Memory document** per athlete in PostgreSQL. It holds nuanced
preferences, recurring context, coaching patterns, useful summaries, and other durable narrative
memory without a complex memory-item schema. Goals, coaching constraints, clinician instructions,
plans, performed results, intake entries, and provider observations remain structured canonical
records and may be summarized or linked from the document. The assistant reads relevant memory
through a narrow tool and proposes Markdown patches with a visible diff; material or sensitive
changes require confirmation. Conversation transcripts do not enter memory automatically.

**Status:** Accepted on 2026-08-31

## Round 9: canonical domain model

**Status:** Accepted on 2026-08-31

❓ **Q54** - **Planning hierarchy**: What durable levels should connect long-term intent to today's
workout without requiring every session to belong to a formal program?

➡️ Use Training goal → Training block → Training week → Training session. A block expresses a
time-bounded strategy for the current emphasis; a week groups intent and load in the Athlete's
local calendar; a session contains one executable plan. Blocks and weeks are optional so ad-hoc,
recovery, and unplanned sessions remain valid. Each level has stable identity and material
revisions.

---

❓ **Q55** - **Training-session lifecycle**: Should scheduling, execution, provider reconciliation,
and publication form one long status enum?

➡️ Keep independent state axes. Planning is `draft | proposed | scheduled | cancelled`; execution
is `not started | active | paused | completed | abandoned`; each provider link has its own
`unmatched | matched | needs repair` state; each publication has `not requested | queued |
published | failed`. This avoids impossible combined states and allows a completed session to
remain unreconciled or unpublished.

**Later lifecycle clarification:** Q78 adds `reviewing` as the canonical editable post-workout
execution state. Its `ready` label is a Train presentation state mapped to durable `not_started`.

---

❓ **Q56** - **Exercise identity and modality structure**: How should one model represent strength,
running, cardio, mobility, and recovery without forcing them into the same fields?

➡️ Give each Exercise a stable identity and explicit variants for equipment, grip, stance,
unilateral side, or other meaningfully different execution. A session contains ordered
modality-specific items behind one small interface: strength uses prescribed/performed sets, reps,
load, effort, and rest; endurance uses duration, distance, intensity, and segments;
mobility/recovery uses duration, instructions, range, and symptom response. Share lifecycle and
ordering, not one universal result shape.

---

❓ **Q57** - **Health observations and weigh-ins**: When several HealthKit samples describe one scale
event or multiple sources report the same day, should the system deduplicate them?

➡️ Preserve every provider observation. Create a derived Weigh-in that groups body mass, body-fat,
and lean-mass samples from the same source/device within a short time tolerance. Store UTC time and
the Athlete's capture timezone. Daily views may select the latest Weigh-in by local day, but never
delete or overwrite other samples.

---

❓ **Q58** - **Nutrition entries and presets**: Should historical entries follow later changes to a
reusable preset?

➡️ No. An Intake preset is a versioned template; creating an Intake entry snapshots its calories,
protein, carbohydrates, fat, water, label, quantity, and timestamp. Editing a preset affects only
future entries. Daily totals are derived using the Athlete's local day and entries remain editable
through material corrections rather than preset propagation.

---

❓ **Q59** - **Memory-document shape**: Should the raw Markdown document be completely unstructured,
or use stable headings that allow focused retrieval and patching?

➡️ Keep one raw Markdown body with lightweight stable headings such as current context,
preferences, recurring patterns, coaching notes, and open hypotheses. Store append-only document
revisions with actor, reason, source conversation, and timestamp. Expose narrow read-by-section and
propose-patch tools; do not create a table of memory atoms or send the full document when one
section is enough.

---

❓ **Q60** - **Goal and constraint applicability**: How precisely should goals and hard coaching
constraints identify where and when they apply?

➡️ Give goals a target, time window, priority, current status, and optional measurable outcome.
Give coaching constraints an effective interval and applicability to the whole Athlete, a
modality, an Exercise, or a specific session. Constraints are hard limits; softer likes and
dislikes belong in preferences or the Memory document. Every supersession retains its reason.

## Round 10: record semantics

**Status:** Accepted on 2026-08-31

❓ **Q61** - **Planned versus performed**: Should logging a workout update the plan in place, or
create a separate record of what actually happened?

➡️ A Training session references the exact immutable plan revision opened for execution. Its
Performance record stores performed modality items, sets, results, subjective feedback, and
unplanned additions separately. Every performed item may link to its prescription, but actual data
never overwrites planned data. Plan-versus-actual and adherence are derived comparisons.

---

❓ **Q62** - **Finalization and corrections**: Must every tap during a workout create history, or
only material changes after the session is completed?

➡️ Treat the active Performance record as an editable working draft. Completing or abandoning the
session finalizes a material revision. Later corrections append a new revision with actor, reason,
and prior value; they never rewrite the finalized result. Confirmed deletion creates a tombstone.
Do not audit every keystroke or intermediate rest-timer update.

---

❓ **Q63** - **Time and units**: What canonical representation prevents provider and locale
differences from changing meaning?

➡️ Store instants in UTC together with the relevant IANA timezone and derive local calendar dates.
Use canonical SI quantities—kilograms, metres, seconds, and 0–1 ratios—while preserving the
original value and unit when imported or entered. Keep nutrition energy in kilocalories because
that is the product-facing convention. Presentation may convert units without changing stored
meaning.

---

❓ **Q64** - **Exercise catalogue and aliases**: Who owns canonical Exercise identity when imported
files and conversations use inconsistent names?

➡️ The product owns a personal Exercise catalogue with stable IDs, canonical names, aliases, and
explicit variants. Renaming does not change identity or history. Imports map known aliases;
unknown or ambiguous names create review candidates and never auto-merge based only on text
similarity.

---

❓ **Q65** - **Derived metrics**: Should summaries such as working load, adherence, trend, readiness,
or training load become editable source facts?

➡️ No. Derived metrics are recomputable projections with a versioned definition, source revision
IDs, computation time, and freshness. The current view may cache the newest value, but the product
retains the version used by a material coaching decision. Formula changes never rewrite provider
observations or performed results.

## Round 11: primary product workflows

**Status:** Accepted on 2026-08-31; external recording and publication clarified in Q73–Q76

❓ **Q66** - **Weekly planning**: What must happen between asking for next week's plan and changing
the scheduled Training sessions?

➡️ The assistant reviews goals and emphasis, the current block, availability, equipment, recent
performance, recovery/sleep, pain, and known events, then produces a versioned week proposal with
trade-offs and changes from the prior plan. The Athlete may approve the whole week or individual
sessions. Existing scheduled work remains unchanged until approval.

---

❓ **Q67** - **Morning briefing**: What should the proactive daily interaction contain without
becoming a dashboard dump?

➡️ Show a concise readiness interpretation with data freshness, today's planned session, material
changes since planning, active pain/illness constraints, and the most relevant nutrition or
recovery action. State when data is missing and never chase WHOOP Strain as a target. Generate at
the scheduled morning window or on first open and allow dismissal, follow-up, or opening today's
plan.

---

❓ **Q68** - **Pre-workout check**: Which last-minute facts may change the session?

➡️ Ask only for current energy, soreness or pain, available time, equipment, and any material change
not already known. The assistant may explain and propose reduced volume, reordered work, or
substitutions, but the opened plan changes only through approval or a matching pre-approved rule.
The check can be skipped when no clarification is needed.

---

❓ **Q69** - **Live workout**: What is the minimum focused interaction during execution?

➡️ Keep the current item and set or segment primary, with previous result, target, next action,
quick completion/edit, rest timer, notes, skip, add, and substitute controls. Persist each material
result promptly. AI help is available on demand and may propose adjustments, but logging and timers
must not depend on an AI response. A transient same-device queue may retry failed saves even though
full offline mode is not required.

---

❓ **Q70** - **Post-workout review**: What must happen before a Performance record is finalized?

➡️ Review plan versus actual, unplanned work, effort, pain/symptom response, notes, and obvious
errors. Finalization produces the completed revision immediately; WHOOP matching and publication
continue asynchronously. The assistant may then propose progression, plan, or Memory-document
changes through their normal approval paths.

---

❓ **Q71** - **Conversation workflow**: How should separate persistent conversations interact with
plans, workouts, and records?

➡️ Conversations are searchable named threads under one Assistant identity. A turn may use narrow
read tools, cite the relevant personal records and freshness, open a focused planner/workout/review
surface, or create a proposal. Threads never become the only location of a fact, decision, or
unfinished command.

---

❓ **Q72** - **Dashboard and insights**: What deserves persistent space outside conversation?

➡️ Prioritize today's readiness and plan, current-week progress, relevant health and nutrition
trends, upcoming sessions, open approvals, and sync/repair problems. An Insight appears only when it
has a defined purpose, source revisions, freshness, explanation, and actionable consequence; the
Athlete can dismiss or snooze it. Avoid a comprehensive metric wall.

## Round 11 external recording and publication clarification

❓ **Q73** - **External-recorder plan**: Starting WHOOP and Apple Watch for the same session can
create overlapping records, and more than one configured Publication route can create duplicate
Strava activities. What exactly should the pre-workout checklist require?

➡️ Give each Training session an explicit list of expected External recorders and exactly one
Publication route. Defaults may vary by modality and template. The pre-workout step asks the Athlete
to confirm each intended recorder and warns when two configured sources can publish the same
activity. Do not require all three for every session.

---

❓ **Q74** - **WHOOP completion handoff**: Since WHOOP exposes no supported workout or
exercise-result write API, should the product restore the current manual Strength AI step as an
optional convenience?

➡️ Yes. Save and finalize the product Performance record first, then optionally generate a
copy-ready WHOOP Strength AI summary, open the relevant WHOOP surface where possible, and let the
Athlete mark the handoff complete or skipped. Never describe this as an automatic push and never
make it mandatory for product completion.

---

❓ **Q75** - **Strava completion route**: Should the first product attempt direct Strava API
publication, or preserve WHOOP-to-Strava while making failures easier to handle?

➡️ Keep WHOOP-to-Strava as the initial Publication route. Show an explicit post-workout reminder to
verify or open Strava, and prepare deterministic product-owned title, description, or export data
only when the Athlete chooses a manual repair path. Add direct publication only through the
previously accepted isolated adapter after terms review, and disable the WHOOP route first to avoid
duplicates.

---

❓ **Q76** - **Apple Watch verification**: Should the web-first Caliper bridge ingest HealthKit
Workout records so the product can verify that Apple Watch recording occurred and link it to the
Training session?

➡️ Yes. Add HealthKit Workout as the next purpose-defined Caliper signal for recording verification
and session linking. Do not write another workout to HealthKit when Apple Watch already recorded
one. Product-authored HealthKit workouts remain a later native-iPhone decision.

**Status:** Accepted on 2026-08-31

## Round 12: interaction architecture

**Status:** Accepted on 2026-08-31

❓ **Q77** - **Primary navigation**: How should the assistant-led home coexist with planner,
workout, history, and nutrition surfaces without becoming a generic dashboard application?

➡️ Open into Assistant with today's context and actions. Use primary destinations for Assistant,
Today, Plan, History, and Nutrition. Starting or resuming a workout opens a focused Train surface
rather than a permanent analytics tab. Keep Integrations, Exercise catalogue, Memory document, and
settings under secondary navigation.

---

❓ **Q78** - **Live-workout interaction state**: What state survives navigation, refresh, or an
interrupted session before the Performance record is finalized?

➡️ Use `ready → active ↔ paused → reviewing → completed | abandoned`. Allow only one active
Performance record per Athlete, persist current item/set/segment and pending saves, show a global
resume affordance, and require confirmation before abandonment. `reviewing` is the editable
post-workout state before finalization.

---

❓ **Q79** - **Notifications and quiet hours**: Which events deserve proactive interruption?

➡️ Make morning briefing, upcoming workout, and pre-workout reminders individually opt-in. Allow
local rest-timer completion alerts during an active workout. Notify about integration or backup
failure only when Athlete action is required. Respect quiet hours, provide per-category controls,
and keep in-app state authoritative when web push is unavailable.

---

❓ **Q80** - **Web device roles**: Which device should each web-first experience optimize for?

➡️ Optimize phone-sized web for briefings, conversation, nutrition capture, and live workouts;
optimize desktop for weekly planning, history, trends, repair, and settings. Use one responsive
Next.js application with installable-PWA affordances, not separate web products or a native wrapper.

---

❓ **Q81** - **Failure and synchronization visibility**: Where should pending saves, stale provider
data, unmatched activities, and failed publication appear?

➡️ Keep live save state visible in context and provide one persistent Sync and issues surface with
source freshness, pending work, failures, retry, and manual repair. External outages never block
product-owned planning or Performance finalization. Avoid transient toasts as the only record of a
failure.

## Round 13: modality-specific live workout

**Status:** Accepted on 2026-08-31

❓ **Q82** - **Strength-set contract**: Which fields must a strength Prescription and performed set
support without making every field mandatory during training?

➡️ A Prescription may define set kind, repetitions or range, load, target RPE or RIR, rest, tempo,
and notes. A performed set records actual repetitions, load, optional RPE/RIR, completion or failure,
pain flag, and notes. Default the next entry from the Prescription and previous comparable result;
require only what is needed to establish that the set happened.

---

❓ **Q83** - **Endurance and cardio contract**: How should running, incline walking, cycling, and
other cardio remain structured without duplicating wearable telemetry?

➡️ Model ordered warm-up, work, recovery, and cool-down segments with a duration or distance target
and optional pace, speed, power, incline, or intensity zone. The Performance record stores actual
duration, distance, completed segments, and perceived effort; detailed heart-rate and route streams
remain Provider observations linked from the External activity.

---

❓ **Q84** - **Mobility and recovery contract**: What deserves structure beyond a completion
checkbox?

➡️ Support ordered activities with duration or repetitions, side, instructions, optional range or
hold target, completion, symptom response, and notes. Keep these fields optional and avoid inventing
load or set semantics where they add no coaching value.

---

❓ **Q85** - **Exercise grouping**: How should supersets, circuits, warm-ups, and ordinary sequential
work share one live flow?

➡️ Organize ordered session items into groups with `sequence`, `superset`, or `circuit` execution
mode and optional rounds. A warm-up is an ordinary labelled group, not a separate session model.
The live player advances according to group mode while still allowing the Athlete to move directly
to any item.

---

❓ **Q86** - **Rest timer**: Should rest be only transient UI state or part of the Performance
record?

➡️ A Prescription may provide a default rest duration. Completing a strength set starts the timer
automatically unless disabled; the Athlete may skip, extend, or restart it. Persist timer state for
resume and record actual rest duration when the timer is used, but never require waiting for it or
block the next set.

---

❓ **Q87** - **Adjustments during execution**: Which changes apply immediately and which require
Assistant approval?

➡️ Athlete-initiated edits, skips, additions, reordering, and substitutions apply immediately and
create an Adjustment with before/after, reason, and actor. Assistant-proposed changes require
approval or a matching pre-approved rule. All adjustments preserve the opened Prescription and
appear in post-workout review.

---

❓ **Q88** - **Subjective feedback and pain**: How much feedback should interrupt the live workout?

➡️ Keep per-set effort and notes optional. Offer a quick item-level pain/symptom control and collect
session RPE, energy, and relevant pain response during review. Pain above the configured safety
threshold, instability, catching, or altered movement interrupts the item and invokes the safety
flow; ordinary feedback never forces a form between sets.

## Round 14: Phase 1 product slice

**Status:** Accepted on 2026-08-31

**Q89 settled:** Phase 1 replaces the daily external-AI-chat workflow for workout planning,
provider-grounded discussion, result tracking, WHOOP/Strava handoff, and durable memory context. It
does not attempt to expose the full target architecture.

❓ **Q90** - **Phase 1 surfaces**: Which product surfaces are necessary for that daily loop?

➡️ Ship Assistant, Today, Plan, Train, and basic History. Keep Memory review and Integrations under
settings. Treat Today as the initial dashboard. Do not ship a separate analytics dashboard,
Exercise-catalogue manager, Sync centre, or Nutrition destination unless the core loop needs them;
surface relevant status in context.

---

❓ **Q91** - **Phase 1 Assistant workflows**: Which AI interactions must replace the current chats?

➡️ Support an on-demand or morning briefing, discussion and approval of today's plan, narrow tools
for relevant WHOOP/HealthKit/history/memory data, conversational capture into a confirmable
Performance draft, on-demand adjustment help during training, post-workout review, and proposed
Memory-document patches. Defer general autonomous agents and broad analytics.

---

❓ **Q92** - **Phase 1 workout logging**: How much of the accepted modality model should appear in
the first Train UI?

➡️ Optimize for straightforward strength sessions: ordered items, reps, load, optional effort,
rest timer, notes/pain, skip, add, and substitute. Allow simple group labels where the imported plan
uses supersets or circuits. For cardio, mobility, and recovery, capture a basic duration/result and
notes first; keep advanced segments and optional fields in the model but out of the initial UI.

---

❓ **Q93** - **Phase 1 provider scope**: Which integrations must be automatic before the daily chat
workflow is considered replaced?

➡️ Read and reconcile WHOOP profile/body, recovery, sleep, cycles, and workouts; automatically sync
Caliper body-composition and HealthKit Workout records; show the pre-workout recorder checklist;
and support the optional manual WHOOP Strength AI handoff. Keep WHOOP-to-Strava publication. Do not
build direct Strava API integration in Phase 1.

---

❓ **Q94** - **Phase 1 migration**: Must the complete fitness workspace be imported before the
product becomes usable?

➡️ Run one purpose-built import of the current Athlete profile, plan, sessions, decisions, open
threads, nutrition notes, Memory context, and body-composition history. Produce a review report for
ambiguous Exercise aliases and rejected records. Do not build a generic self-service importer or
migration UI.

---

❓ **Q95** - **Phase 1 deferrals**: Which already accepted capabilities should remain designed but
unshipped?

➡️ Defer dedicated calorie/water tracking, advanced dashboard insights, push notifications, full
offline behavior, advanced cardio programming, direct Strava publishing, native iPhone UI,
multi-user support, and complex configuration. Carry existing nutrition guidance into Memory
context. Promote any item only if its absence prevents the daily replacement loop.

---

❓ **Q96** - **Phase 1 acceptance bar**: What observable evidence proves the daily chats and folder
workflow have actually been replaced?

➡️ Complete two consecutive normal training weeks, including at least four workouts and one
mid-plan adjustment, without using an external AI chat, editing operational fitness Markdown,
running provider CLIs, reconciling IDs manually, or moving Caliper JSON. Source apps remain allowed
for recording and publication. Every day must support grounded discussion, plan confirmation,
result capture, finalization, and durable memory.

## Round 15: Phase 1 system contracts

**Status:** Accepted on 2026-08-31

❓ **Q97** - **Module interfaces**: Where should Phase 1 place deep seams without creating one
shallow module per entity?

➡️ Use deep modules for Identity, Core record, Workout execution, Memory document, Assistant,
Provider integrations, and Durable work. Their interfaces expose product use cases and invariants,
not database tables or generic CRUD. Keep domain policy free of frameworks; persistence and provider
adapters satisfy internal seams used by both production and tests.

---

❓ **Q98** - **Phase 1 Assistant tools**: Which narrow tools are sufficient to replace the daily
chat without exposing generic record access?

➡️ Provide task-oriented reads for today's plan, recent Performance, recovery/sleep, body
composition, linked HealthKit/WHOOP workouts, relevant Memory sections, and current constraints.
Provide proposal tools for plan adjustment, Performance-draft update, workout adjustment, and
Memory patch. No generic SQL, arbitrary file access, provider credentials, or direct mutating tool.

---

❓ **Q99** - **Phase 1 screen contracts**: What is the smallest responsibility of each included
surface?

➡️ Assistant owns conversation and proposals; Today owns briefing and the next action; Plan owns
the current week and session approval; Train owns pre-workout, logging, review, and handoff; History
owns completed-session inspection and correction; Settings owns Memory review and integration
freshness. A concern has one primary home even when linked elsewhere.

---

❓ **Q100** - **Migration contract**: How can the one-time fitness import be safe to rerun and easy
to review?

➡️ Hash every source file, assign stable import-run and source-record identities, parse into a
staging model, and produce counts, rejected records, Exercise-alias candidates, and a diff before
commit. The accepted import writes idempotently and retains source references. Rerunning the same
inputs creates no duplicates; changed inputs require a new reviewed import run.

---

❓ **Q101** - **Verification contract**: Which automated and human checks must exist before the
two-week acceptance pilot?

➡️ Require domain/interface unit tests, schema and provider-fixture contract tests, PostgreSQL
integration tests, and browser tests for briefing → plan approval → Train → review → Memory patch.
Add deterministic checks for approval bypass, Strava-to-AI leakage, sensitive logs, preview-data
isolation, and idempotent retries. CI runs the full Oxc/TypeScript/Vitest gates. The two-week pilot
is product acceptance, not a substitute for automated verification.

## Round 16: delivery and cutover

**Status:** Accepted on 2026-08-31

❓ **Q102** - **Implementation sequence**: In what order should vertical slices become usable
without building disconnected infrastructure first?

➡️ Build: (1) repository, identity, database, and synthetic fixtures; (2) Core record, migration,
Plan/History, and Memory; (3) WHOOP and Caliper ingestion with freshness; (4) read-only Assistant
briefing and context tools; (5) plan and Memory proposals with approvals; (6) Train, review, and
conversational result capture; (7) recorder checklist, WHOOP/Strava handoff, and the acceptance
pilot. Each slice ends in a usable product path and green gates.

---

❓ **Q103** - **Environment contract**: Where may real health data and provider credentials exist?

➡️ Production is the only environment with real health data, WHOOP credentials, Caliper devices,
or billable AI access. Local development and Vercel previews use synthetic provider fixtures,
separate Neon/Auth0/Blob resources, and non-production keys. Preview creation must fail closed when
isolation is missing rather than falling back to production.

---

❓ **Q104** - **Cutover and rollback**: How should the product take authority from the fitness
workspace without maintaining a permanent dual-write period?

➡️ Complete migration dry runs and one end-to-end smoke workout, then run the reviewed final import,
freeze the fitness workspace as read-only, and begin the two-week pilot. If a blocking product
failure requires rollback, export new product-owned records to documented Markdown/JSON before
temporarily reopening the workspace. Do not dual-write during normal operation.

---

❓ **Q105** - **Release gates**: What must be true before the real-data pilot begins?

➡️ Require green CI; reviewed migration report; production/preview isolation; owner recovery and
Caliper revocation; successful WHOOP and HealthKit sync; approval, safety, idempotency, and
Strava-exclusion checks; no sensitive logs or workflow payloads; a current encrypted source archive
copy; and one successful real end-to-end smoke workout.

---

❓ **Q106** - **Docs-ready terminal condition**: When may discovery stop even though later-product
features remain deferred?

➡️ Stop when the product, Phase 1, domain, workflows, interaction, engineering, platform research,
ADRs, module interfaces, migration, delivery plan, and acceptance criteria are internally
consistent; every Phase 1 decision is closed; and every unresolved item is explicitly deferred
outside Phase 1. Then run one contradiction and missing-branch audit and ask for final shared-
understanding confirmation before implementation.

## Final audit

**Status:** Complete and confirmed on 2026-08-31

The contradiction, completeness, and selected-platform feasibility audits found stale target versus
Phase 1 scope, inconsistent External-recorder and execution-state language, and missing
implementation-facing contracts. The remediation:

- separated target Nutrition/Sync surfaces from the Phase 1 navigation;
- mapped Train `ready` to canonical `not_started` and retained `reviewing`;
- reserved External recorder for WHOOP/Apple Watch and Publication route for Strava;
- specified identity/device trust, Assistant proposals/consent, WHOOP reconciliation, Caliper
  transport, object storage, and migration mapping;
- added ADR 0021's fail-closed provider/model data-policy gate; and
- replaced stale open-architecture language with accepted documents and explicit deferrals.

A second audit found no material product or architecture blocker and no broken internal link.
Provider terms, platform capacity, environment isolation, and real-device behavior remain factual
pre-release verification gates, not open design choices. No Phase 1 decision remains open.
Filip confirmed the final shared understanding on 2026-08-31; discovery is closed.
