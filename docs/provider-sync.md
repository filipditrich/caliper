# Phase 1 provider-synchronization contract

**Status:** Phase 1 contract

## WHOOP authorization and history

The owner grants only `read:profile`, `read:body_measurement`, `read:cycles`, `read:recovery`,
`read:sleep`, `read:workout`, and `offline`. The backend stores granted scopes and rotating tokens
under envelope encryption. One PostgreSQL lease serializes refresh per connection; rotated access
and refresh tokens commit atomically before another request may use them.

Initial connection imports all history exposed through the granted scopes using cursor pagination.
Every fetched response enters the encrypted source archive before normalization. Provider IDs are
stable identities; `updated_at` or the strongest published source version produces immutable
Provider-observation versions. Deletions append tombstones.

WHOOP workout reads remain aggregate-only. Assistant tools and UI must not imply that WHOOP supplies
exercises, sets, repetitions, loads, or the product's Performance record.

## Webhook path

The ingress route verifies the documented WHOOP HMAC signature and timestamp before committing a
minimal durable receipt. `trace_id` deduplicates delivery only. A valid event schedules a fetch of
the named workout, sleep, or recovery resource; the event body is a change hint, not source
evidence. Unknown, duplicate, late, and deletion events remain idempotent.

## Reconciliation matrix

| Resource | Change path | Phase 1 reconciliation |
| --- | --- | --- |
| Profile | no webhook | on connection, explicit refresh, and monthly full audit |
| Body measurement | no webhook | daily 30-day overlap plus monthly full audit |
| Cycle | no webhook | daily 30-day overlap plus monthly full audit |
| Recovery | signed webhook | exact fetch plus daily 7-day overlap and monthly full audit |
| Sleep | signed webhook | exact fetch plus daily 7-day overlap and monthly full audit |
| Workout | signed webhook | exact fetch plus daily 7-day overlap and monthly full audit |

The daily Vercel Cron only enqueues leased reconciliation work and may be missed or duplicated.
First open enqueues an on-demand refresh when required context is stale. A monthly full audit is
split into cursor-page jobs and stops at published rate limits; it does not require one long
Function invocation. Every window boundary overlaps and every fetch is idempotent.

## Freshness

Freshness is calculated per source/resource from last successful source fetch and the period the
record describes:

- today's recovery/sleep context is stale after six hours without a successful refresh;
- cycle and body data is stale after 24 hours;
- a completed product workout expected to have a WHOOP recorder is `awaiting_match` until two hours
  after finalization, then `needs_attention`;
- provider connection or authorization failure is immediately actionable; and
- a cold Neon wake or queued job is `refreshing`, not a source failure.

The Assistant receives freshness and partial-data state with every WHOOP projection and must not
present stale data as current.

## Workout matching

An unmatched WHOOP aggregate may auto-link to a product Training session only when:

- modality mapping is compatible;
- the records share the Athlete's local calendar context;
- their time ranges overlap by at least 50% of the shorter record or their start times differ by no
  more than 20 minutes; and
- exactly one candidate satisfies the rule.

The link stores rule version and evidence. Zero candidates remain pending; multiple candidates or
contradictory existing links enter `needs_repair`. Settings → Integrations and History provide
manual link, unlink, and ignore actions with confirmation. Matching never changes exercise-level
Performance facts.

## External handoff and Strava

WHOOP-to-Strava remains an external Publication route. Phase 1 stores only the Athlete's configured
route, checklist state, and product-owned verification/repair notes; it has no Strava API
credential, response, ID lookup, MCP call, or imported Strava material. Manual repair output is
deterministically generated from the product Performance record and must not ingest Strava exports
or responses.

Optional WHOOP Strength AI text is also generated from the finalized product Performance record.
Marking it complete records an Athlete-reported handoff, not a verified WHOOP write.

## Durable-work behavior

Cron and webhook work claims PostgreSQL rows with expiring leases. Retry uses bounded exponential
backoff with jitter and respects provider rate-limit headers. Terminal authorization, scope, schema,
and policy failures require Athlete action; transient provider/network failures remain retryable.
Workflow and telemetry payloads contain opaque IDs only.

## Verification

Captured fixtures and integration tests cover rotating-token races, missing scopes, webhook
signature/timestamp rejection, duplicate/missed events, every reconciliation window, pagination,
429 handling, deletion, stale-state transitions, aggregate-only tool output, ambiguous workout
matching, and deterministic Strava exclusion.
