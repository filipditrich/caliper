# Domain model

**Status:** Canonical relationships and Phase 1 semantics settled

This document specifies the canonical product concepts and relationships. It complements
[`CONTEXT.md`](./CONTEXT.md), which defines language only.

## Relationship overview

```mermaid
flowchart TD
    Athlete --> Goal[Training goals]
    Athlete --> Constraint[Coaching constraints]
    Athlete --> Memory[Memory document]
    Athlete --> Block[Training blocks]
    Block -. optional .-> Week[Training weeks]
    Week -. optional .-> Session[Training sessions]
    Athlete --> Session
    Session --> Item[Modality-specific session items]
    Item --> Exercise
    Exercise --> Variant[Exercise variants]
    Session --> Link[External-activity links]
    Athlete --> Observation[Provider observations]
    Observation --> WeighIn[Derived weigh-ins]
    Athlete --> Entry[Intake entries]
    Preset[Intake presets] -. snapshots values .-> Entry
```

Blocks and weeks organize sessions but are not required parents. Every durable concept has a stable
identity, current projection, and material revision history where its prior meaning remains
coaching-relevant.

## Athlete, goals, and constraints

The initial Core record contains one Athlete. The model does not assume that singleton forever:
Athlete identity remains explicit so future productization does not require mixing personal
records.

A Training goal has:

- a target and optional measurable outcome;
- an effective time window;
- a priority and current status; and
- a revision history with the reason for supersession.

Several goals may coexist, but one Training emphasis is current. A Coaching constraint is a hard
limit with an effective interval and applicability to the whole Athlete, a Training modality, an
Exercise, or a specific Training session. Likes, dislikes, and conveniences are preferences rather
than constraints.

## Planning hierarchy

The hierarchy is:

1. **Training goal:** the desired outcome.
2. **Training block:** an optional time-bounded strategy for advancing prioritized goals.
3. **Training week:** an optional Athlete-local calendar grouping for intent and load.
4. **Training session:** one executable planned and performed training occasion.

Ad-hoc, unplanned, recovery, and standalone sessions may link directly to the Athlete. Removing an
organizational parent does not remove the session or its history.

## Training-session state

One combined status would create invalid combinations, so a Training session has independent axes:

| Axis | States |
| --- | --- |
| Planning | `draft`, `proposed`, `scheduled`, `cancelled` |
| Execution | `not_started`, `active`, `paused`, `reviewing`, `completed`, `abandoned` |
| Provider link | `unmatched`, `matched`, `needs_repair` per provider record |
| Publication | `not_requested`, `queued`, `published`, `failed` per destination |

A completed session may remain unmatched or unpublished. Reconciliation and publication failures
do not reopen or invalidate the performed Training session.

Only one Performance record may be active per Athlete. `reviewing` is the editable post-workout
state before finalization; `completed` begins only after the Athlete confirms the review.
The Train UI's `ready` state is a presentation state for an opened Performance draft whose
Training-session execution remains `not_started`; beginning the first active work transitions it to
`active`. `ready` is not another durable execution enum value.

## External recording and publication

Each Training session lists zero or more expected External recorders and exactly one Publication
route. The recorder checklist is session-specific because WHOOP and Apple Watch can create
overlapping records, while their configured routes can publish duplicate Strava activities.

WHOOP-to-Strava is the initial Publication route. WHOOP cannot accept product workout results
through its public API, so an optional Strength AI handoff remains explicitly manual. Caliper
imports HealthKit Workout records to verify and link Apple Watch recording without writing a
duplicate workout. Any future direct Strava publisher replaces the WHOOP route and remains isolated
from AI.

## Exercises and modality-specific items

An Exercise is a stable product-owned identity. An Exercise variant captures a coaching-relevant
difference such as equipment, grip, stance, unilateral side, or another execution dimension.
Spelling and imported names are aliases, not variants.

A Training session contains ordered items that share identity, order, lifecycle, notes, and
Exercise references while retaining modality-specific contracts:

| Modality | Planned and performed shape |
| --- | --- |
| Strength | sets, repetitions, load, effort, and rest |
| Running and endurance/cardio | duration, distance, intensity, and segments |
| Mobility and recovery | duration, instructions, range, and symptom response |

The product does not force cardio or recovery into a strength-set structure. The exact separation
of prescription, performance, correction, and deviation follows the contract below.

### Strength

A strength Prescription may define set kind, repetitions or range, load, target RPE or RIR, rest,
tempo, and notes. A performed set records actual repetitions, load, optional RPE/RIR, completion or
failure, pain flag, and notes. Only the fields needed to establish what happened are required; the
rest use progressive disclosure and default from the Prescription or previous comparable result.

### Endurance and cardio

An endurance Prescription may contain ordered warm-up, work, recovery, and cool-down segments with
duration or distance and optional pace, speed, power, incline, or intensity zone. Performance
records actual duration, distance, completed segments, and perceived effort. Detailed telemetry
remains a linked Provider observation rather than being duplicated.

### Mobility and recovery

These items may record duration or repetitions, side, instructions, optional range or hold target,
completion, symptom response, and notes. Fields remain optional and do not imitate strength
semantics without a coaching need.

### Groups, timers, and adjustments

Ordered items may form `sequence`, `superset`, or `circuit` groups with optional rounds. Warm-up is
a labelled group rather than another session model. The live player follows group order but allows
direct item navigation.

A strength Prescription may provide default rest. Completing a set may start a resumable timer that
can be skipped, extended, or restarted and records actual rest when used. It never blocks progress.

Athlete-initiated edits, skips, additions, reordering, and substitutions apply immediately and
create an Adjustment with before/after, reason, and actor. Assistant-proposed adjustments require
approval or a matching pre-approved rule. Optional item pain/symptom capture invokes the safety
flow at configured thresholds; routine feedback never forces a form between sets.

## Planned versus performed

A Training session references the exact plan revision opened for execution. The plan owns ordered
Prescriptions; a separate Performance record owns performed modality items, sets, results,
subjective feedback, and unplanned additions. A performed item may reference the Prescription it
attempted, but never mutates it.

Plan-versus-actual, completion, adherence, and deviation are Derived metrics. Unplanned items are
valid Performance-record content rather than retroactive plan edits.

## Finalization and correction

An active Performance record is an editable working draft. Completing or abandoning execution
finalizes one material revision. A later correction creates a new revision with actor, reason,
timestamp, and prior value. Confirmed deletion creates a tombstone.

Transient UI state, keystrokes, and rest-timer updates are not revisioned individually. Provider
observations remain immutable and use their own source-version and deletion semantics.

## Time and quantities

- Store instants in UTC with the relevant IANA timezone; derive local calendar dates.
- Canonical mass is kilograms, distance is metres, duration is seconds, and ratios use 0–1.
- Nutrition energy uses kilocalories as the product-facing canonical unit.
- Preserve the original value and unit for imported or manually entered quantities.
- Presentation may convert units without changing canonical meaning.

## Exercise catalogue

The product owns a personal catalogue of stable Exercise IDs, canonical names, aliases, and
explicit variants. Renaming an Exercise does not change identity or history. Imports map known
aliases; unknown or ambiguous names create review candidates and never merge solely through text
similarity.

## Derived metrics

A Derived metric records its versioned definition, source revision IDs, computation time, and
freshness. Current projections may cache the newest value. When a material coaching decision uses a
metric, the product retains the exact metric version and inputs referenced by that decision.
Formula changes never rewrite Provider observations or Performance records.

## Provider observations and Weigh-ins

Every WHOOP or HealthKit fact is retained as an immutable Provider observation with source identity,
source version, source time, ingestion time, provenance, and deletion state. Similar values are not
destructively deduplicated.

A Weigh-in is a derived grouping of body-mass, body-fat, and lean-mass observations from the same
source and device within one short measurement interval. UTC time and the Athlete's capture
timezone are retained. A local-day view may select the latest Weigh-in for display without deleting
other samples.

## Nutrition

An Intake preset is a versioned personal template. Creating an Intake entry snapshots its label,
quantity, calories, protein, carbohydrates, fat, water, and timestamp. Later preset changes affect
future entries only. Historical corrections create material entry revisions. Daily totals are
derived using the Athlete's local calendar day.

## Memory document

Each Athlete has one raw Markdown Memory document with lightweight stable headings such as:

- current context;
- preferences;
- recurring patterns;
- coaching notes; and
- open hypotheses.

The document has append-only revisions with actor, reason, source conversation, and timestamp. The
assistant reads only relevant sections and proposes visible Markdown patches. Material or sensitive
patches require confirmation. Structured goals, constraints, clinical instructions, plans,
performed results, intake, and provider observations remain canonical outside the document.
Derived summaries and low-risk observations may update automatically when the revision records
their provenance, confidence, and expiry. They never silently promote an inference into a goal,
constraint, preference, clinician instruction, or other durable source fact.

## Actions and approvals

A model may create a Command proposal but cannot mutate a durable or external record directly. A
proposal moves through approval or rejection, stale-state validation, deterministic execution, and
a recorded outcome. The approved command is bound to identity, consent, policy, expected record
version, expiry, and idempotency key. Pre-approved live rules use the same record without another
prompt.
