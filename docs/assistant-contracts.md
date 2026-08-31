# Phase 1 Assistant contracts

**Status:** Phase 1 transport and authority contract

Versioned schemas in `packages/contracts` are the shared boundary between Assistant adapters, Core
record commands, Workout execution, and UI. Model-native tool formats adapt to these contracts and
never become canonical.

## Task request

Every Assistant run receives:

- contract version, task kind, request ID, Athlete and conversation identity;
- bounded recent-message IDs and current product-summary revision;
- consent revision and allowed health-data classes;
- pending Command-proposal IDs;
- task-specific initial projection and source freshness; and
- locale, current UTC time, and Athlete timezone.

The initial projection contains only the minimum fields for the named task. Tool reads return typed
projections with source IDs/revisions and freshness, never provider payloads or generic records.

## Proposal envelope

Every durable proposal contains:

- `schemaVersion`, `proposalId`, `kind`, `status`, and timestamps;
- actor, Athlete, conversation, and originating Assistant-run identity;
- target aggregate ID and `expectedRevisionId`;
- typed command payload;
- deterministic human-readable preview built outside the model;
- explanation, evidence references, assumptions, and uncertainty;
- policy/consent revision, `expiresAt`, and `idempotencyKey`; and
- approval, execution receipt, failure, and supersession fields when applicable.

The state machine is:

```text
proposed → awaiting_approval → approved | rejected | stale
approved → executing → succeeded | failed
```

`approved` does not imply execution succeeded. Validation may move an awaiting or approved proposal
to `stale`; editing a proposal creates a replacement identity. Repeating an execution with the same
idempotency key returns its prior outcome.

## Phase 1 proposal kinds

### `plan_adjustment`

Contains the exact current plan revision, affected session/items, old and proposed Prescriptions,
reason, trade-offs, and expected resulting diff.

### `performance_draft_update`

Contains the active Performance draft revision and explicit result operations. Conversational
capture shows a preview and requires Athlete confirmation before writing. Direct Athlete input in
Train remains an immediate Athlete command rather than an Assistant proposal.

### `in_workout_adjustment`

Contains the opened Prescription, proposed replacement, safety impact, and active workout revision.
Phase 1 ships with no pre-approved Assistant rules; every Assistant-generated live adjustment
requires quick confirmation.

### `memory_patch`

Contains base Memory revision, named sections, unified Markdown diff, provenance, and classification
as `low_risk_derived` or `material_or_sensitive`. Material/sensitive patches require approval.
Low-risk derived summaries may execute automatically only when policy records source revisions,
confidence, expiry, and a reversible outcome; they cannot alter goals, constraints, preferences,
clinician instructions, or source facts.

## Execution boundary

Before execution, the product rechecks authenticated identity, named capability, consent, proposal
status/expiry, policy revision, expected target revision, and idempotency. Core record or Workout
execution applies the typed command transactionally and records the resulting revision. The model
has no commit credential or direct mutation tool.

## AI-processing consent

First Assistant use presents a separate consent screen naming:

- the exact approved model provider(s);
- Phase 1 data classes eligible for disclosure;
- task purposes;
- the disclosure ledger and retention-policy link; and
- revocation consequences.

The Core record stores the accepted consent-document revision. Assistant tasks remain blocked until
acceptance. Adding a provider or materially broader data class requires another explicit consent;
changing an internal model within the same reviewed provider/policy may use the existing consent
only when the document says so.

## Streaming and failure

Streaming text is provisional presentation. A proposal becomes actionable only after complete
schema validation and policy checks. Interrupted or invalid output creates no durable mutation.
Tool, provider, and model failures preserve the Athlete's product workflow and expose retryable or
terminal state without health content in logs.

## Verification

Contract tests cover every schema version and state transition; expected-revision staleness;
expiry; duplicate execution; approval bypass; malformed model output; unauthorized data classes;
provider fallback eligibility; automatic versus confirmable Memory patches; and no-op/rejected
commands. Browser tests assert that the preview shown at approval is exactly the command executed.
