# Integration capability research

Status: research snapshot, not an ADR  
Checked: 2026-08-30  
Sources: current first-party documentation, API references, and platform terms only

This note records what the planned personal health and fitness assistant can rely on from WHOOP, Strava, and Apple HealthKit. It separates published contracts from missing capabilities and architectural conclusions. Provider behavior and terms can change; re-check them before implementation and before any public launch.

## Decision-relevant summary

| Integration | Read | Write | Change notification | Critical boundary |
| --- | --- | --- | --- | --- |
| WHOOP member API | Profile, body measurements, cycles, recovery, sleep, aggregate workouts | No fitness-data writes in the public member API | Workout, sleep, and recovery webhooks | Strength Trainer is visible only as an aggregate workout; exercises and sets are not exposed |
| Strava V3 API | Activities, activity details, laps, zones, streams, and related athlete data subject to scopes | Manual activity creation, file upload, and limited activity editing | Activity create/delete and selected updates; athlete deauthorization | The current API Policy forbids using Strava API data to operate an AI application; the official Strava MCP is the supported AI path |
| Apple HealthKit | Authorized types in the HealthKit store on a supported Apple device | Authorized writable types in the local HealthKit store | On-device observer/background delivery, followed by queries | HealthKit is not a server API. A native supported-device app must read locally and relay explicitly to the product backend |

The largest architecture consequence is Strava: the desired assistant must not ingest data obtained from the Strava API into an LLM, embeddings, retrieval, evaluation, or other AI operation under the [current Strava API Policy, §5.3](https://www.strava.com/legal/api_policy). This is true even for derived, aggregated, anonymized, or model-output forms. Direct Strava API integration can still serve non-AI sync/display/publishing functions within the remaining terms, but it cannot be the data path into the assistant.

## WHOOP

### Documented contract

The ordinary member integration uses OAuth 2.0 authorization-code grants. The public scopes are `read:profile`, `read:body_measurement`, `read:cycles`, `read:recovery`, `read:sleep`, and `read:workout`; `offline` is requested to receive a refresh token. The [WHOOP API reference](https://developer.whoop.com/api/) exposes:

- basic profile and body measurements (height, weight, maximum heart rate);
- physiological cycles, including day strain, energy, and aggregate heart rate;
- recovery, including recovery score, resting heart rate, HRV, and, when available/scored, SpO2 and skin temperature;
- sleep and naps, including stage-duration summaries, sleep need, respiratory rate, performance, consistency, and efficiency;
- workouts, including activity type, time range, strain, aggregate heart rate, energy, distance/elevation where relevant, and heart-rate-zone durations.

Collection endpoints are cursor-paginated, accept time filters, default to 10 items, and allow at most 25 per page. WHOOP v2 uses UUIDs for sleep and workout activities while cycles remain integer IDs. A legacy mapping endpoint converts a v1 activity ID to its v2 UUID. These details are part of the [published reference](https://developer.whoop.com/api/).

The member-facing data surface is read-only. The reference documents no standard OAuth endpoint to create, edit, or delete workouts, exercises, cycles, recovery, sleep, profile data, or body measurements. Its only state-changing member endpoint revokes OAuth access. Separate diagnostic/lab write endpoints exist for specially authorized healthcare partners, but they are not ordinary member fitness APIs; WHOOP documents that distinction in its [partner overview](https://developer.whoop.com/docs/partner/overview/).

OAuth access tokens are short-lived and their actual lifetime is returned in `expires_in`. The `offline` scope is required for a refresh token. Refreshing rotates both tokens: the previous access token and previous refresh token are invalidated, so concurrent refreshes can race and WHOOP says the first succeeds while a second can fail. The refresh call uses the client ID and client secret; WHOOP says the secret must not be exposed in browser or mobile code. See the [OAuth guide](https://developer.whoop.com/docs/developing/oauth/) and [getting-started security guidance](https://developer.whoop.com/docs/developing/getting-started/).

Default limits are 100 requests per minute and 10,000 per day per client. WHOOP returns `X-RateLimit-Limit`, `X-RateLimit-Remaining`, and `X-RateLimit-Reset`; excess requests receive 429. Increases can be requested. See [API rate limiting](https://developer.whoop.com/docs/developing/rate-limiting/).

WHOOP's [webhook contract](https://developer.whoop.com/docs/developing/webhooks/) provides v2 `workout.updated/deleted`, `sleep.updated/deleted`, and `recovery.updated/deleted` events. Creation is represented by `updated`. There are no cycle/day-strain or body-measurement events. A webhook is only a change notice; the app must fetch the current resource. The current v2 model uses UUIDs, including the associated sleep UUID for recovery events. Deliveries may be duplicated or missed, failed deliveries are retried five times over about an hour, `trace_id` can deduplicate deliveries, and WHOOP explicitly recommends reconciliation polling. Requests can be authenticated using `X-WHOOP-Signature` and `X-WHOOP-Signature-Timestamp` with the documented HMAC-SHA256 construction.

WHOOP apps can be used immediately for development with up to 10 members; broader use requires approval, a privacy policy, and adherence to brand/design rules. See [app approval](https://developer.whoop.com/docs/developing/app-approval/).

### Unavailable or undocumented

- Strength Trainer sessions are readable as workout records (sport ID 123), but the public workout schema contains no routine, exercise, set, repetition, load, rest, muscular-load/strain, or per-set fields. The [API changelog](https://developer.whoop.com/docs/api-changelog/) confirms Strength Trainer workout availability, while the [workout model](https://developer.whoop.com/docs/developing/user-data/workout/) shows only session-level and physiological aggregates.
- There is no documented public fitness write API, so the product cannot create a WHOOP workout, program a Strength Trainer routine, write completed sets, or correct WHOOP data.
- There are no documented webhooks for cycle/day strain or body measurements.
- The published OAuth guide does not document PKCE. Absence from the public contract is not proof that private WHOOP capabilities do not exist and is not permission to use private endpoints.

### Contract and architecture implications

- Treat WHOOP as a read-only external source of physiological and workout aggregates. The product must own plans, exercises, prescribed sets, performed sets, loads, subjective results, and coaching history.
- Keep the client secret and rotating tokens in a server-side credential vault, serialize refresh per WHOOP connection, and let iOS/web clients call the product backend rather than WHOOP directly.
- Combine signed v2 webhooks with scheduled overlap-window reconciliation. Use provider resource IDs as identity, `updated_at` for source versioning, `trace_id` only for delivery deduplication, and retain tombstones for deletions.
- Correlate a WHOOP Strength Trainer aggregate to a product-owned completed session using time/type plus a manual repair path. Do not make exercise-level WHOOP import a requirement.
- WHOOP's [API Terms](https://developer.whoop.com/api-terms-of-use/) require an accurate privacy policy, encryption in transit and at rest, explicit authorization, and explicit opt-in before exposing WHOOP data to another user or third party. They also restrict permanent copies/caching unless the data owner or law expressly permits it and prohibit competing with WHOOP. For this personal product, record explicit consent for backend retention and any AI-provider processing; obtain a product/legal reading before a multi-user launch. The current published terms contain no Strava-like explicit AI ban, but that absence does not override the other data-use restrictions.

## Strava

### Documented technical contract

Strava uses OAuth 2.0. A user can decline individual requested scopes, so the application must store and honor the granted set. Relevant scopes are:

- `activity:read` for activities visible to Everyone or Followers, excluding privacy-zone data;
- `activity:read_all` for the above plus privacy-zone data and Only You activities;
- `activity:write` for manual activity creation, uploads, and editing activities visible at the granted read level.

Access tokens expire six hours after creation. Token responses return a refresh token that may rotate; once a new refresh token is returned, the old refresh token is invalid immediately. Client ID and secret are required for exchange/refresh. See [Strava authentication](https://developers.strava.com/docs/authentication/).

The [V3 API reference](https://developers.strava.com/docs/reference/) supports listing an athlete's activities with time/page filters, reading an owned activity, laps, zones, and selected time-series streams. It also supports:

- `POST /activities` to create a manual summary activity with name, sport type, local start, elapsed time, and optional description, distance, trainer, and commute flags;
- `POST /uploads` to asynchronously upload FIT, TCX, GPX, or limited JSON activity data;
- `PUT /activities/{id}` to edit the documented `UpdatableActivity` fields: commute, trainer, hide-from-home, description, name, sport type, and gear.

The public reference documents no activity-delete endpoint. A manual activity does not carry raw streams or structured sets. File upload is the richer creation path.

Strava's current [upload contract](https://developers.strava.com/docs/uploads/) accepts structured strength-training sets through FIT or its limited JSON format for Weight Training, HIIT, Workout, and CrossFit activities. JSON sets can contain a supported exercise identifier, repetitions, kilograms, duration, and start time, with optional time/active/heart-rate streams. Upload processing is asynchronous. The caller receives an upload ID, polls status, and eventually receives an activity ID or an error.

Uploads undergo malformed-data and duplicate checks. `external_id` should be a unique identifier. A duplicate can finish with an error such as “duplicate of activity 21234316”; the public docs do not promise general idempotent success for retries. The ordinary activity read schema does not document returning the uploaded strength-set structure, so publishing sets does not establish a round-trip set store.

The [Webhook Events API](https://developers.strava.com/docs/webhooks/) gives each application one subscription covering all authorized athletes. It emits activity create/delete events and updates to title, type, and privacy, plus athlete deauthorization. The callback must return 200 within two seconds; failed pushes are retried up to three total attempts, and processing should be asynchronous. Events carry object IDs and limited change metadata, so consumers fetch current state as needed. Strava documents callback verification at subscription creation but no per-event HMAC signature in the published webhook contract.

Default rate limits are an overall 200 requests per 15 minutes and 2,000 per day, plus a separate non-upload limit of 100 per 15 minutes and 1,000 per day. `POST /activities`, `POST /uploads`, and media upload are excluded from the non-upload bucket but still count toward overall limits. Limits and usage are returned in response headers; excess receives 429. New applications begin in Single Player Mode for the developer's own account, and creating an app requires a Strava subscription. See [rate limits and athlete capacity](https://developers.strava.com/docs/rate-limits/).

### Current AI-policy blocker

Effective 2026-06-01, [Strava API Policy §5.3](https://www.strava.com/legal/api_policy) prohibits using Strava API Materials or Strava Data directly or indirectly to develop, train, evaluate, **or operate** any AI application. It explicitly includes grounding, embeddings, retrieval-augmented generation, ingestion into context windows or working memory, and derived/aggregated/anonymized/model-output forms. Section 5.4 also prohibits combining Strava API data with other customer data for analytics or other purposes. This is a contractual boundary, not merely an API limitation.

Strava identifies its own MCP as the supported AI-mediated path. The [official Strava MCP documentation](https://support.strava.com/en-us/articles/15401531-strava-mcp-connector) says it is subscriber-only, read-only, scoped to the athlete's account, and currently rolling out through supported Anthropic/Claude clients. It cannot upload or edit activities. Current first-party documentation does not promise that a third-party product can embed this MCP, persist its output, or combine its output with WHOOP/HealthKit data.

### Unavailable or undocumented

- No public activity-delete endpoint.
- No documented read-back endpoint for the structured strength sets accepted by upload.
- No general idempotency-key contract for manual creation or uploads; duplicate detection is a processing behavior, not a transactional guarantee.
- No webhook for every field or processing-stage change, and no documented per-delivery HMAC signature.
- No documented authorization for a bespoke AI assistant to use data obtained through the V3 API. The policy expressly says the opposite.

### Contract and architecture implications

- Do **not** place Strava API responses, derived metrics, or stored Strava API records in the assistant's context, embeddings, RAG index, prompts, model evaluation, or cross-source analytics.
- Keep any direct V3 integration in a hard non-AI boundary for account linking, source-attributed display, reconciliation, or publishing, and obtain a terms review before deciding even that boundary is worthwhile for this product.
- Treat the official Strava MCP as a separate optional experience unless Strava documents and authorizes custom-product embedding. It currently cannot be the write path.
- If publishing product-recorded activities, use a stable product `external_id`, persist upload ID and resulting activity ID, serialize retries, and treat duplicate errors as a reconciliation signal rather than an idempotent success guarantee.
- Because only selected changes generate webhooks, pair them with bounded reconciliation when permitted by the product's approved non-AI use.
- [ADR 0005](../adr/0005-isolate-strava-from-ai.md) resolves this constraint by excluding
  Strava-derived data from AI and cross-source processing. A manual Strava export may be governed
  differently, but this research did not establish permission to use exports in a persistent
  custom AI product.

## Apple HealthKit

### Documented contract and device boundary

HealthKit is a framework over a local HealthKit store, not a remote REST API. Apple says iPhone, Apple Watch, Vision Pro, and iPadOS 17+ each have a store and HealthKit syncs data between those stores. macOS 13+ and older iPadOS can include HealthKit code but have no store; `isHealthDataAvailable()` returns false and they cannot read or write. See [About the HealthKit framework](https://developer.apple.com/documentation/healthkit/about-the-healthkit-framework) and [Setting up HealthKit](https://developer.apple.com/documentation/healthkit/setting-up-healthkit).

Therefore “iOS-only” is slightly imprecise: supported iOS/iPadOS/watchOS/visionOS apps can access a local store, but a server and a normal macOS process cannot. For this planned product, the iOS app is the practical HealthKit bridge to a server-backed web/Mac experience.

The app must have the HealthKit entitlement, declare separate read/write usage descriptions, check availability, and request authorization per data type. Read and write grants are independent and fine-grained. A person can grant only a limited recent-history window. To avoid leaking sensitive information, HealthKit does not reveal whether read permission for a type was denied: unauthorized reads look like no data (or show only samples written by the app). Write authorization status can be queried. See [Authorizing access to health data](https://developer.apple.com/documentation/healthkit/authorizing-access-to-health-data) and [`authorizationStatus(for:)`](https://developer.apple.com/documentation/healthkit/hkhealthstore/authorizationstatus(for:)).

Read paths include one-shot sample/statistics queries and change-oriented anchored queries. An anchored query returns the initial matching snapshot and, on later runs with the saved anchor, samples added or deleted since that anchor. An observer query only signals that something changed, so the app must run another query to retrieve changes. Apple describes these roles in [Reading data from HealthKit](https://developer.apple.com/documentation/healthkit/reading-data-from-healthkit) and [Executing observer queries](https://developer.apple.com/documentation/healthkit/executing-observer-queries).

With the background-delivery entitlement, the app can register observer queries and ask HealthKit to wake it at up to a requested frequency. Delivery is coalesced and subject to type-specific maximums (for example, iOS step count is capped at hourly), not a realtime guarantee. The app must install observers at launch and call the completion handler after processing; repeated failure can cause HealthKit to stop background deliveries. See [`enableBackgroundDelivery`](https://developer.apple.com/documentation/healthkit/hkhealthstore/enablebackgrounddelivery(for:frequency:withcompletion:)).

The device stores HealthKit data locally and encrypts the store while locked. A background app may be unable to read while the device is locked, although writes can be temporarily cached. See [Protecting user privacy](https://developer.apple.com/documentation/healthkit/protecting-user-privacy). This makes background export eventually consistent by design.

Every retrieved `HKObject` has a UUID plus provenance: `sourceRevision` identifies the app/device and its version/OS/product type, while `device` can identify the generating hardware. See [`sourceRevision`](https://developer.apple.com/documentation/healthkit/hkobject/sourcerevision) and [`HKSourceRevision`](https://developer.apple.com/documentation/healthkit/hksourcerevision).

For objects the product writes, `HKMetadataKeySyncIdentifier` plus `HKMetadataKeySyncVersion` provides source-managed replacement semantics: saving a higher version replaces a matching lower version. It is not a universal provider identifier for arbitrary samples written by other apps. Apple documents this in [`HKMetadataKeySyncIdentifier`](https://developer.apple.com/documentation/healthkit/hkmetadatakeysyncidentifier) and [`HKMetadataKeySyncVersion`](https://developer.apple.com/documentation/healthkit/hkmetadatakeysyncversion). Deleted objects retain their UUID and only sync identifier/version metadata, so deletion ingestion must not depend on other metadata.

### Privacy and server-backed constraints

System HealthKit authorization permits the app to read or write the local store; it is not blanket consent for onward server or AI-provider disclosure. Apple's [privacy guidance](https://developer.apple.com/documentation/healthkit/protecting-user-privacy) requires express user permission before disclosing HealthKit-derived information to a third party, and even then only when that party provides a health or fitness service. The app must clearly disclose its uses and provide a privacy policy. Advertising/data-broker use is forbidden.

The [App Review Guidelines, §5.1.3](https://developer.apple.com/app-store/review/guidelines/) prohibit storing personal health information in iCloud and require disclosure of the specific health data collected from the device. They do not establish a general prohibition on a properly disclosed, secured first-party backend, but backend transfer and third-party AI processing need explicit, purpose-specific consent and appropriate safeguards.

### Unavailable or undocumented

- There is no HealthKit server token, remote server query, server webhook, or cross-platform REST API in the published framework.
- Background delivery is not guaranteed realtime execution and does not deliver changed samples in its notification.
- Read denial cannot be distinguished from an empty store for a type, and the user may revoke or narrow access outside the app.
- Sync identifiers are not guaranteed on samples from other sources and must not be used as a universal deduplication key.

### Architecture implications

- Implement a native HealthKit sync agent in the iOS app. It should use observer notifications to trigger anchored queries, persist an anchor per object type locally, upload additions and tombstones idempotently to the product backend, and retry after unlock/network recovery.
- Make HealthKit status explicitly eventual: show last successful device sync and distinguish “no samples visible” from “permission granted,” because the API deliberately prevents the latter determination.
- Store HealthKit UUID, sample type, timestamps, `sourceRevision`, device, available external/sync metadata, and ingesting-device identity. Preserve provenance rather than flattening duplicate-looking samples from several sources.
- For product-authored HealthKit samples, derive a stable sync identifier from the product record ID and increment the sync version for corrections. Do not create a second HealthKit sample on each retry.
- Do not use iCloud/CloudKit for the product's personal-health backend. Use an encrypted first-party store with explicit export/delete controls and separate, revocable consent for AI-provider processing.
- The Mac/web product can consume the product backend's normalized copy, but it cannot directly inspect the HealthKit store. If the iOS app has not run, is offline, is locked, or lacks authorization, server-side data will be stale or incomplete.

## Cross-provider conclusions to carry into ADRs

1. The product must own its plan, exercise, set, result, subjective-feedback, goal, and coaching-memory models. No provider offers that complete canonical contract.
2. WHOOP can supply recovery/sleep/strain/workout aggregates to the product and its assistant, subject to consent and WHOOP's terms, but not Strength Trainer set detail or writes.
3. HealthKit requires an iOS-side sync adapter and explicit consent for backend and AI processing. It is a source/provenance graph, not a simple server feed.
4. Strava's current policy blocks the originally imagined “pull Strava through API, combine it with WHOOP/HealthKit, and discuss it with AI” design. This is not an implementation inconvenience; it is an architecture-level constraint requiring a product decision.
5. All three integrations are eventually consistent. Store provider IDs and versions, process webhooks/background notifications asynchronously, preserve deletions, reconcile periodically, expose last-sync/freshness, and make every import/export idempotent.

