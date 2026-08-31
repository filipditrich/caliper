# Interaction architecture

**Status:** Target interaction settled; Phase 1 reduction specified

This document describes the target product. Phase 1 uses Assistant, Today, Plan, Train, basic
History, and Settings; it defers the Nutrition destination, push notifications, and standalone
Sync-and-issues surface. In Phase 1, Settings → Integrations is the persistent sync/repair home and
Today or Train shows contextual failures.

## Navigation

The application opens into **Assistant**, showing today's context and available actions. Primary
destinations are:

- **Assistant:** conversation, briefings, proposals, and workflow entry points;
- **Today:** readiness, today's plan, active constraints, relevant nutrition/recovery action, and
  current issues;
- **Plan:** Training blocks, weeks, sessions, and approvals;
- **History:** Performance records, observations, trends, and corrections; and
- **Nutrition:** Intake entries, presets, totals, and habits.

Starting or resuming execution opens a focused **Train** surface rather than a permanent analytics
destination. An active workout remains globally resumable. Exercise catalogue, Memory document,
Integrations, Sync and issues, and settings use secondary navigation.

## Device roles

One responsive installable web application serves every device:

| Surface | Primary responsibilities |
| --- | --- |
| Phone-sized web | morning briefing, conversation, Intake capture, pre-workout, live workout, and post-workout review |
| Desktop web | weekly planning, history, trends, manual repair, Memory review, integrations, and settings |

Responsive priority does not prohibit a workflow on another device. The first product is a PWA, not
a native wrapper. The later native iPhone application is a separate product phase.

## Live-workout interaction state

The focused interaction state is:

```text
ready → active ↔ paused → reviewing → completed
                           └────────→ abandoned
```

Only one Performance record may be active per Athlete. The product persists current item, current
set or segment, timer state, and pending saves. Navigation or refresh exposes a global resume
affordance. Abandonment requires confirmation.

`ready` is the UI state for an opened Performance draft while the canonical execution axis remains
`not_started`; the first active work moves it to `active`.
`reviewing` is the editable post-workout state. `completed` begins only after the Athlete finalizes
the Performance record. Provider matching, manual WHOOP handoff, and publication continue
independently.

## Target notifications

These categories are independently opt-in:

- morning briefing;
- upcoming Training session;
- pre-workout check; and
- integration, publication, or backup failure requiring Athlete action.

Rest-timer completion may produce a local alert only while a workout is active. Quiet hours apply
to proactive categories. In-app state is authoritative when push is unavailable, delayed, or
denied. No new provider measurement produces a notification merely because it arrived.

## Target pending and failed work

The current surface shows pending-save state next to affected work. One persistent **Sync and
issues** surface shows:

- last successful synchronization and freshness by source;
- pending inbox/outbox and upload work;
- unmatched or ambiguous External activities;
- failed publication or manual handoff;
- retry state; and
- available manual repair.

Transient toasts may acknowledge a result but are never the only record of failure. An external
outage does not block product-owned planning, logging, review, or Performance finalization.

## Sensitive-state rules

- Authenticated health responses are private and non-cacheable.
- Routes, query strings, notifications, and browser titles contain no health values.
- Preview deployments use synthetic data and credentials.
- A notification links to authenticated product context rather than including sensitive detail in
  the notification body.
