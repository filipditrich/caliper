# Product workflows

**Status:** Primary workflows and external recording routes settled

## Weekly planning

The Assistant reviews:

- current goals, Training emphasis, Coaching constraints, and Training block;
- availability, equipment, travel, and known events;
- recent Performance records and progression;
- permitted recovery, sleep, pain, illness, and nutrition context; and
- unresolved sessions, approvals, or data-quality problems.

It produces a versioned Training-week proposal that explains trade-offs and changes from the prior
plan. The Athlete may approve the whole week or individual sessions. Existing scheduled work does
not change until approval.

## Morning briefing

The briefing is concise and action-oriented:

1. readiness interpretation and source freshness;
2. today's planned Training session;
3. material changes since planning;
4. active pain, illness, or other Coaching constraints; and
5. the most relevant recovery or nutrition action.

Missing or stale data is explicit. The briefing never treats WHOOP Strain as a target. In Phase 1,
first open of the Athlete's local day generates it on demand; the daily Cron may precompute it as a
best-effort optimization but is not a delivery guarantee. It may be dismissed, discussed, or used
to open today's plan.

## Pre-workout check

The check asks only for facts not already known:

- current energy;
- soreness, pain, illness, or movement concern;
- available time;
- available equipment; and
- another material change since planning.

The Assistant may propose reduced volume, reordered work, or substitutions. The opened plan changes
only through approval or a matching pre-approved rule. The check may be skipped when no
clarification is needed.

The final step shows the configured external-recording checklist for the session. Each session
lists its expected External recorders and exactly one Publication route. The Athlete consciously
confirms or dismisses each expected WHOOP or Apple Watch recording action and acknowledges the
configured Publication route. The product warns when two configured sources could publish
duplicate Strava activities.

## Live workout

The focused surface prioritizes:

- current item and set or segment;
- current target and previous comparable result;
- next action;
- quick completion and correction;
- rest timer;
- notes;
- skip, add, and substitute controls; and
- on-demand Assistant help.

Every material performed result is persisted promptly. Logging and timers never wait for an AI
response. Failed saves remain visibly pending and retry on the same device; full offline support is
not a first-version requirement.

The live player supports strength sets, structured endurance segments, and lightweight
mobility/recovery completion without presenting irrelevant fields. Optional details use progressive
disclosure. Sequence, superset, and circuit groups affect advancement but never prevent direct item
navigation. Rest timers may auto-start from Prescriptions and remain skippable.

An Assistant adjustment creates a Command proposal with the current Prescription, proposed
replacement, reason, and expected session revision. Approval or a pre-approved rule precedes the
change. Athlete-initiated edits apply immediately and remain visible as Adjustments.

## Post-workout review

Before finalization, the Athlete reviews:

- plan versus actual;
- skipped, substituted, and unplanned work;
- session and item effort;
- pain or symptom response;
- notes; and
- obvious entry errors.

Finalization creates the completed Performance-record revision immediately. WHOOP matching and any
publication continue asynchronously and never block completion. The Assistant may propose
progression, future-plan, or Memory-document changes through normal approval.

The product cannot write results to WHOOP through the public API. An optional generated Strength AI
handoff provides copy-ready text, opens WHOOP where possible, and lets the Athlete mark the handoff
complete or skipped; it is not a required workflow. WHOOP-to-Strava is the initial Publication
route. The product may remind the Athlete to verify or open Strava and prepare deterministic manual
repair data. Direct product publication remains conditional on an isolated adapter and terms review
and replaces rather than duplicates WHOOP publication.

When Apple Watch is an expected External recorder, Caliper imports the resulting HealthKit Workout
record and links it to the Training session. The product does not write a duplicate HealthKit
Workout.

## Conversation

One Assistant identity spans searchable named conversations. Each turn receives bounded recent
history, a product-owned summary, pending approvals, and a small task context. Narrow read tools may
retrieve additional records and expose their source and freshness.

A conversation can open the planner, live workout, review, or another focused surface and can
create Command proposals. It never becomes the only durable location of a fact, decision, or
unfinished command.

## Today and later Insights

Persistent space prioritizes:

- today's readiness and plan;
- current-week progress;
- relevant health and nutrition trends;
- upcoming sessions;
- pending approvals; and
- synchronization or repair problems.

An Insight requires a defined purpose, source revisions, freshness, explanation, and actionable
consequence. It may be dismissed or snoozed. Today is not a comprehensive metric wall; advanced
Insights remain deferred from Phase 1.
