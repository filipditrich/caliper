# Phase 1: replace the daily AI-chat workflow

**Status:** Accepted product slice; implementation remains out of scope

## Outcome

Phase 1 replaces the external AI chats and local operational fitness files used during a normal
training day. The Athlete can discuss and confirm the plan, ground the Assistant in relevant
WHOOP/Apple Health/history/Memory context, track performed results, complete the external recording
handoff, and retain durable context entirely inside the product.

The first phase proves one complete simple loop. It does not expose every capability already
designed for the target product.

## Daily loop

1. **Brief:** The Assistant explains today's readiness, source freshness, active constraints, and
   planned session.
2. **Discuss:** The Athlete asks questions; narrow tools retrieve only the specific plan, history,
   WHOOP, HealthKit, or Memory data needed.
3. **Confirm:** The Athlete approves today's plan or an Assistant-proposed adjustment.
4. **Prepare:** The pre-workout check captures material changes and confirms expected External
   recorders and the one Publication route.
5. **Train:** The Athlete records straightforward strength results in Train; AI help is optional and
   non-blocking.
6. **Review:** The product compares plan with actual, captures effort/pain/notes, and finalizes the
   Performance record.
7. **Handoff:** WHOOP matching and WHOOP-to-Strava publication continue externally. The product may
   prepare optional manual WHOOP text or Strava repair data.
8. **Remember:** The Assistant proposes relevant Memory-document patches and future plan changes
   through their normal approval paths.

## Included surfaces

- **Assistant:** briefing, conversation, tools, proposals, and entry into focused workflows.
- **Today:** readiness, today's plan, active constraints, and relevant pending work.
- **Plan:** current plan, scheduled sessions, and approval of proposed changes.
- **Train:** pre-workout, focused execution, review, and handoff.
- **History:** basic completed-session review and correction.
- **Settings:** Memory document review and integration status.

Today is the first dashboard. There is no separate analytics dashboard or first-phase Sync centre;
relevant freshness and failures appear in context and settings.

## Included Assistant behavior

- on-demand or morning readiness briefing;
- discussion and approval of today's plan;
- narrow read tools for relevant WHOOP, HealthKit, history, and Memory context;
- conversational capture into a confirmable Performance draft;
- on-demand adjustment help during training;
- post-workout review;
- proposed plan and Memory-document changes; and
- deterministic safety and approval enforcement outside the model.

There are no general autonomous agents, arbitrary database tools, bulk context dumps, or broad
cross-source analytics.
First Assistant use requires the separate, versioned AI-processing consent defined in
[Assistant contracts](./assistant-contracts.md).

## Workout logging

The initial Train UI is strength-first:

- ordered items;
- repetitions and load;
- optional effort;
- rest timer;
- notes and pain;
- skip, add, and substitute; and
- simple labels for imported supersets or circuits.

Cardio, mobility, and recovery initially capture basic duration/result and notes. Their richer
accepted model remains hidden until a later phase needs it. Optional strength fields also stay
behind progressive disclosure.

## Integrations

Phase 1 includes:

- WHOOP OAuth, profile/body, recovery, sleep, cycles, and workout synchronization;
- automatic Caliper synchronization for body composition and HealthKit Workout records;
- WHOOP and Apple Watch recording reminders configured per session;
- product-to-WHOOP aggregate matching;
- optional copy-ready WHOOP Strength AI handoff;
- WHOOP-to-Strava as the single initial Publication route; and
- manual Strava verification or repair help.

Phase 1 has no direct Strava API integration and never claims to write workout results to WHOOP.
Manual Strava help uses product-owned facts only and never ingests Strava API, MCP, or export data.
Automatic HealthKit behavior requires the scoped Caliper-repository work in
[Caliper synchronization](./caliper-sync.md); it is part of Phase 1 Slice 2, not an existing
capability.

## Migration and cutover

One purpose-built import covers:

- Athlete profile, goals, constraints, and equipment;
- current plan and historical sessions;
- decisions and open threads;
- nutrition notes;
- existing Memory context; and
- body-composition history.

The import retains source files as evidence and reports rejected records and ambiguous Exercise
aliases for review. It is not a reusable self-service migration product. After acceptance, the
fitness workspace becomes a read-only archive rather than a parallel runtime.

## Explicit deferrals

- dedicated calorie, macronutrient, and water tracking;
- advanced dashboards and Insights;
- push notifications;
- full offline mode;
- advanced endurance/cardio programming and UI;
- direct Strava publishing;
- native iPhone product UI;
- multi-user productization;
- self-service migration;
- complex configuration; and
- every optional field not required by the daily loop.

Existing nutrition guidance remains available through imported Memory context.

## Acceptance

Phase 1 is accepted after two consecutive normal training weeks containing at least four completed
workouts and one mid-plan adjustment without:

- using an external AI chat for the workflow;
- editing operational fitness Markdown;
- invoking a folder-based agent;
- running WHOOP or Strava CLIs;
- reconciling provider IDs manually; or
- moving Caliper JSON manually.

Source applications remain permitted where they genuinely record or publish. Each training day
must support grounded discussion, plan confirmation, performed-result capture, finalization,
external handoff, and durable Memory context. External outages may delay synchronization but do not
invalidate product-owned completion.
