# Platform capability research

Status: research snapshot, not an ADR  
Checked: 2026-08-31  
Sources: current first-party documentation, product pages, and first-party changelogs only

This note records which hosted-platform contracts the planned personal health and fitness assistant can rely on. It separates published capabilities from architectural interpretation. Limits and beta products are volatile; re-check them before implementation and before changing plans.

## Settled product constraints

These are inputs to the research, not recommendations:

- The product is a cost-first, personal, non-commercial project.
- The frontend and as much infrastructure as sensible should run on Vercel Hobby.
- GCP or Cloudflare should be introduced only where Vercel cannot meet a need or is meaningfully worse.
- There is no HIPAA/BAA or regional-residency requirement.
- Postgres is the server-authoritative record.
- Authentication uses passkeys.
- Inbound and outbound work must be durable.
- AI execution is stateless and product-controlled.
- Sensitive health data must never appear in logs or preview environments.

## Decision-relevant summary

| Concern | Verified contract, checked 2026-08-31 | Decision consequence |
| --- | --- | --- |
| Web/API compute | Vercel Hobby Fluid compute provides 2 GB / 1 vCPU, a 300-second maximum invocation, and 4.5 MB request and response bodies ([Functions limits](https://vercel.com/docs/functions/limitations)) | Suitable candidate for bounded APIs and workers, not a durable queue or unbounded process |
| Scheduling | Hobby Cron is daily at most, may arrive anywhere in the selected hour, is best effort, can be missed or duplicated, and does not retry failures ([Cron pricing](https://vercel.com/docs/cron-jobs/usage-and-pricing), [Cron management](https://vercel.com/docs/cron-jobs/manage-cron-jobs)) | Reconciliation backstop only; it cannot be the delivery guarantee for the inbox/outbox |
| Durable execution | Workflows supports durable replay and unlimited run/sleep duration on Hobby, with 50,000 events and 1 GB written per month; completed-run state is retained one day ([Workflows](https://vercel.com/docs/workflows), [pricing and limits](https://vercel.com/docs/workflows/pricing)) | Candidate executor over durable Postgres records; not the canonical inbox/outbox or long-term audit store |
| Object storage | Vercel Blob supports private encrypted objects up to 5 TB, but its public docs do not state an unambiguous numeric Hobby monthly allowance or a native lifecycle policy ([Blob pricing](https://vercel.com/docs/vercel-blob/usage-and-pricing), [Blob security](https://vercel.com/docs/vercel-blob/security)) | Selected by ADR 0014 for short-lived active objects, subject to quota verification and product-owned cleanup |
| Application encryption | Vercel KMS is a signing service for JWTs/messages, not a documented encrypt/decrypt KMS; sensitive environment variables are runtime-readable secrets ([KMS](https://vercel.com/docs/kms), [environment variables](https://vercel.com/docs/environment-variables)) | Application-level envelope encryption has no documented customer-managed Vercel KMS primitive |
| AI routing | AI Gateway says its own service deletes prompts and responses after completion, but provider-level ZDR enforcement is Pro/Enterprise only and is not the default routing policy ([ZDR](https://vercel.com/docs/ai-gateway/security-and-compliance/zdr)) | ADR 0010 and ADR 0021 require separate upstream eligibility review before any model receives real health data |
| Canonical database | Neon Free provides 0.5 GB storage/project, 100 CU-hours/project/month, 10 branches/project, and mandatory scale-to-zero after five idle minutes ([Neon plans](https://neon.com/docs/introduction/plans)) | Selected by ADR 0014, with measured capacity and recovery limits as explicit upgrade gates |
| Passkeys | Auth0 includes passkeys on Free and supports web/native flows, but expressly requires another authentication method; passkey-only is unsupported ([Auth0 pricing](https://auth0.com/pricing), [passwordless database connections](https://auth0.com/docs/authenticate/database-connections/passwordless-authentication-for-db-connect)) | “Passkeys” can be primary authentication, but not the sole recovery/fallback mechanism |
| Alternative object retention | R2 Standard includes 10 GB-month, 1 million Class A operations, 10 million Class B operations, and free direct egress; lifecycle rules can expire objects ([R2 pricing](https://developers.cloudflare.com/r2/pricing/), [object lifecycles](https://developers.cloudflare.com/r2/buckets/object-lifecycles/)) | Selected by ADRs 0014 and 0016 for the encrypted source archive, with growth as an upgrade gate |

## Vercel Functions

### Verified capabilities — Checked 2026-08-31

Fluid compute is the current Vercel Functions execution model and is enabled by default for new projects. It reuses instances for concurrent requests, bills active CPU only while code executes, and continues provisioned-memory accounting while an instance waits on I/O. Hobby includes 4 active CPU hours, 360 GB-hours of provisioned memory, and 1 million invocations per month ([Fluid compute pricing](https://vercel.com/docs/functions/usage-and-pricing)).

For Node.js, Bun, and Python with Fluid compute, Hobby has a 300-second default and maximum duration, 2 GB memory / 1 vCPU that cannot be increased, and a 4.5 MB maximum for each request body and response body. Standard uncompressed bundles are limited to 250 MB, or 500 MB for Python; the separate large-functions beta can accept up to 5 GB for eligible Node.js, Bun, and Python functions ([Functions limits](https://vercel.com/docs/functions/limitations)).

The Edge runtime must start its response within 25 seconds and may stream for up to 300 seconds. A regular function's configured duration includes request processing and sending a streamed response ([Functions limits](https://vercel.com/docs/functions/limitations)).

Functions have a read-only filesystem plus at most 500 MB of writable `/tmp` scratch space. They execute in one region by default, scale down when idle, and may reuse an instance, so neither memory nor `/tmp` is a persistent record ([runtimes](https://vercel.com/docs/functions/runtimes), [Functions overview](https://vercel.com/docs/functions)).

`waitUntil()` can continue a promise after the response, but it shares the invocation's deadline; Vercel cancels pending promises when the function times out ([Functions API](https://vercel.com/docs/functions/functions-api-reference/vercel-functions-package)).

Hobby Runtime Logs retain one hour of function logs. They include application standard output plus request paths and search parameters, so sensitive values can leak even when application code never explicitly prints the request body ([Runtime Logs](https://vercel.com/docs/logs/runtime)).

An older project created before 2025-04-23 and still not using Fluid compute has the legacy Hobby maximum of 60 seconds, not 300 seconds. This is not a contradiction in the current docs; it is a migration-dependent limit ([platform limits](https://vercel.com/docs/limits#vercel-functions)).

### Unavailable or undocumented

- Vercel Functions do not document durable local state, an exactly-once execution contract, or survival beyond the invocation deadline.
- `waitUntil()` is not a durable-work substitute because it remains bounded by the same function timeout.
- The 5 GB bundle path and durations above the ordinary limits are beta capabilities; neither changes Hobby's 300-second execution ceiling.

### Architectural implications

- Use Functions as a candidate HTTP/API and bounded worker runtime. Commit durable intent to Postgres before acknowledging a request that creates follow-up work.
- Do not place inbox/outbox state, locks, offsets, or retry counters in process memory, `/tmp`, or Runtime Cache.
- Upload objects larger than 4.5 MB directly to object storage with narrowly scoped upload authorization rather than proxying their bodies through a Function.
- Keep Function and Postgres regions close. This is especially relevant when Neon wakes from scale-to-zero and for I/O-heavy AI requests.

## Vercel Cron Jobs

### Verified capabilities — Checked 2026-08-31

Cron Jobs are included on every plan and invoke ordinary Vercel Functions, so Function usage and duration limits apply. Hobby permits 100 jobs per project, each no more frequent than once per day, with per-hour precision: a `0 1 * * *` schedule can run from 01:00 through 01:59 ([Cron usage and pricing](https://vercel.com/docs/cron-jobs/usage-and-pricing)).

Cron invokes production deployments only. A `CRON_SECRET` environment variable is sent as a bearer `Authorization` header; Vercel recommends at least 16 random characters and the handler must verify it ([Cron quickstart](https://vercel.com/docs/cron-jobs/quickstart), [Cron management](https://vercel.com/docs/cron-jobs/manage-cron-jobs)).

Delivery is explicitly best effort. A scheduled request can be missed or delivered more than once, failed invocations are not retried, and a later run can overlap an earlier invocation. Vercel recommends idempotent reconciliation and a lock for overlap control ([Cron management](https://vercel.com/docs/cron-jobs/manage-cron-jobs#cron-job-delivery-and-idempotency)).

### Architectural implications

- Hobby Cron is a candidate daily reconciliation trigger, not a durable scheduler or primary queue consumer.
- A run should claim due rows transactionally, use stable operation IDs, tolerate repeats, and sweep from the last durable checkpoint so one missed invocation does not lose work.
- Provider webhooks, user requests, or a durable workflow can initiate prompt work; the daily Cron can detect stranded inbox/outbox rows.
- Put no secrets or health identifiers in the Cron URL because Vercel Runtime Logs retain request paths and search parameters ([Runtime Logs](https://vercel.com/docs/logs/runtime)).

## Vercel Workflows / Workflow Development Kit

### Verified capabilities — Checked 2026-08-31

Vercel Workflows is a managed durable-execution platform built on the open-source Workflow SDK. Workflow functions persist inputs, outputs, steps, sleeps, and errors in an event log; queues invoke stateless step routes, and deterministic replay resumes after crashes or deployments ([Workflows](https://vercel.com/docs/workflows), [concepts](https://vercel.com/docs/workflows/concepts)).

The latest explicit first-party lifecycle announcement found labels the JavaScript/TypeScript Workflow Development Kit **public beta** as of 2025-10-23. Current 2026 documentation calls the hosted product fully managed, but current multi-region instructions still require `workflow@5.0.0-beta.33` or newer. No first-party general-availability announcement was found in this research, so GA status remains unverified ([public-beta announcement](https://vercel.com/changelog/open-source-workflow-dev-kit-is-now-in-public-beta), [Workflows multi-region](https://vercel.com/docs/workflows#multi-region)).

Hobby is explicitly supported through included usage: 50,000 workflow events/month and 1 GB of data written. There is no Hobby allowance for billed retained data; managed state remains available for one day after a run completes. Function compute and Vercel Queue usage are separate meters ([Workflow pricing and limits](https://vercel.com/docs/workflows/pricing)).

Published per-run limits include 25,000 events, 10,000 steps, a 50 MB payload, 2 GB total entity storage, and 240 seconds of replay. Run and sleep duration have no maximum, while each individual step inherits Vercel Function limits. Hobby allows 100,000 Workflow service requests/minute ([Workflow pricing and limits](https://vercel.com/docs/workflows/pricing#workflow-run-limits)).

Workflows encrypts inputs, step arguments, return values, hook payloads, and stream data with per-run keys derived using HKDF-SHA256 and AES-256-GCM. Authorized users can still decrypt data in the browser or CLI, and decryption is audit-logged ([Workflow encryption announcement](https://vercel.com/changelog/workflow-encryption)).

### Unavailable or undocumented

- The public contract promises replay and retries, not exactly-once external side effects.
- One-day post-completion retention on Hobby is not a business-record retention policy.
- The current docs do not establish GA status for the JavaScript/TypeScript SDK despite describing the hosted service as fully managed.
- Workflow observability deliberately records every input and output. Encryption limits access but does not satisfy a literal requirement that health data never be captured in logs or inspectable workflow records.

### Architectural implications

- Workflows is a candidate coordinator for retries, sleeps, and provider calls, but workflow arguments and results should contain opaque record IDs and non-sensitive control metadata only.
- The authoritative inbox, outbox, attempt history, and final result should remain in Postgres. A Workflow run may dispatch or advance those records but must not become their only durable copy.
- Every externally visible effect still needs an idempotency key and a committed result/receipt in Postgres.
- Adoption requires an ADR that accepts the current beta-status ambiguity, the one-day completed-run retention, Queue metering, and the observability surface.

## Vercel Blob

### Verified capabilities — Checked 2026-08-31

Blob supports private and public stores. Private objects require authenticated reads and writes and are normally fetched through an authenticated Function; public object URLs are accessible to anyone who has the link. Connected Vercel projects use short-lived, automatically rotated OIDC credentials by default ([Blob security](https://vercel.com/docs/vercel-blob/security), [private storage](https://vercel.com/docs/vercel-blob/private-storage)).

Stored objects are encrypted at rest with AES-256. This is platform-managed encryption, not a customer-managed application encryption key ([Blob security](https://vercel.com/docs/vercel-blob/security#encryption)).

An object can be up to 5 TB; multipart upload is recommended above 100 MB. Objects above 512 MB are not CDN-cached and every access is a cache miss. Deletes are free, and a deleted blob can remain in CDN cache for up to one minute ([Blob pricing and limits](https://vercel.com/docs/vercel-blob/usage-and-pricing), [`del()`](https://vercel.com/docs/vercel-blob/using-blob-sdk#del)).

Hobby can create 100 Blob stores. The dedicated Blob page currently says Hobby is free “within the usage limits,” blocks access rather than charging overage, and can require waiting 30 days after a limit is exceeded ([Blob pricing](https://vercel.com/docs/vercel-blob/usage-and-pricing#hobby)).

The same pricing page uses 5 GB storage, 100,000 simple operations, 10,000 advanced operations, 100 GB Blob transfer, 10 million Edge Requests, and 100 GB Fast Origin Transfer as “included” quantities in a pricing example, but it does not identify that example as the Hobby contract. The Hobby plan page and global limits page do not publish a complete numeric Blob allowance table. Therefore those quantities are **not treated here as verified Hobby allowances** ([Blob pricing example](https://vercel.com/docs/vercel-blob/usage-and-pricing#pricing-example), [Hobby plan](https://vercel.com/docs/plans/hobby), [platform limits](https://vercel.com/docs/limits)).

The official docs are also inconsistent on one rate limit: the dedicated Blob page says Hobby advanced operations are limited to 900/minute, while the global limits table says 1,500/minute. Both say simple operations are 1,200/minute. Use the conservative 900/minute until Vercel clarifies the contract ([Blob operation limits](https://vercel.com/docs/vercel-blob/usage-and-pricing#operation-rate-limits), [global rate limits](https://vercel.com/docs/limits#rate-limits)).

No native stored-object expiration or lifecycle-rule API is documented. The published interfaces expose list and permanent delete operations, and Vercel's example implements periodic deletion in application code ([Blob SDK](https://vercel.com/docs/vercel-blob/using-blob-sdk), [deletion example](https://vercel.com/docs/vercel-blob/examples#deleting-all-blobs)).

Connecting a store to a project preselects both Production and Preview, giving code in both environments store credentials unless that selection is changed. Runtime Logs include the actual request path and search parameters; sensitive environment-variable redaction covers matching values in **build logs**, not health payloads, object names, URLs, or application `console` output ([Blob SDK setup](https://vercel.com/docs/vercel-blob/using-blob-sdk#getting-started), [Runtime Logs](https://vercel.com/docs/logs/runtime), [sensitive variables](https://vercel.com/docs/environment-variables/sensitive-environment-variables#build-log-redaction)).

### Unavailable or undocumented

- Exact public Hobby monthly allowances are ambiguous in the current official documentation.
- There is no documented native object lifecycle/expiration policy or undelete/version-retention contract.
- Platform AES-256 does not provide application-held keys, per-record cryptographic erasure, or a customer-controlled encrypt/decrypt API.
- Private URLs require authentication, but object pathnames and application routes can still leak metadata through logs if they contain identifiers.

### Architectural implications

- If selected, use a private store, opaque random pathnames, direct multipart uploads, and database authorization before issuing access.
- Explicitly disconnect the production health-data store from Preview, or use a separate preview store containing synthetic data. The dashboard's Production-and-Preview default conflicts with the settled “never in previews” constraint.
- Never log Blob request/response objects, object URLs, pathnames, upload metadata, or signed URLs. Keep sensitive identifiers out of route paths and query strings.
- Retention and erasure would require a product-owned deletion ledger plus idempotent cleanup. If native lifecycle enforcement is required, Vercel Blob currently lacks a documented capability and another object store becomes a legitimate candidate.

## Vercel KMS and environment secrets

### Verified capabilities — Checked 2026-08-31

Vercel KMS creates managed asymmetric signing keys for JWTs and raw messages. Functions authorize signing with deployment OIDC; relying parties verify against a published JWKS. It supports RSA, PSS, ECDSA, and EdDSA algorithms, but not symmetric `HS*` keys. Hobby includes 5,000 signing operations/month ([KMS](https://vercel.com/docs/kms), [KMS pricing and limits](https://vercel.com/docs/kms/pricing)).

Environment variables are encrypted at rest, scoped by deployment environment, readable by application code during builds or Function execution, and limited to 64 KB total per deployment. Ordinary encrypted variables are visible to project users. Variables marked Sensitive become non-readable in the dashboard after creation, but remain readable by the build/runtime to which they are scoped ([environment variables](https://vercel.com/docs/environment-variables), [sensitive environment variables](https://vercel.com/docs/environment-variables/sensitive-environment-variables)).

Sensitive variables are supported only for Production and Preview, not Development. Build-log redaction applies when an exact Sensitive value of at least 32 characters appears; the docs do not promise general runtime-log or structured-payload redaction ([sensitive environment variables](https://vercel.com/docs/environment-variables/sensitive-environment-variables#build-log-redaction)).

### Unavailable or undocumented

- Vercel KMS does not document general `encrypt`, `decrypt`, data-key generation, envelope encryption, symmetric keys, or customer-managed database/blob encryption.
- Environment variables are secret distribution, not a per-record KMS. Rotating one does not re-encrypt stored data automatically.
- No Vercel product in the researched surface documents cryptographic erasure of an individual health record.

### Architectural implications

- Do not infer an application-encryption KMS from the product name. KMS is relevant only if the product needs managed signing.
- If application-level envelope encryption is required, the choice between a tightly controlled Sensitive environment secret and an external encrypt/decrypt KMS requires an ADR. GCP would be in scope only because the needed primitive is undocumented on Vercel.
- Separate Production secrets from Preview and Development, and never pull production credentials into local files.

## Vercel AI Gateway

### Verified capabilities — Checked 2026-08-31

Every Vercel team can use AI Gateway's free tier, but it covers only a subset of models and has model-specific lower rate limits. The public pricing page does not state a stable numeric monthly free-credit amount. Buying credits moves the team to the paid tier and ends the monthly free credit; model tokens are priced at provider list price without Gateway markup ([AI Gateway pricing](https://vercel.com/docs/ai-gateway/pricing)).

Vercel states that the Gateway itself uses zero data retention and permanently deletes prompts and responses after a request completes. Separately, provider-level ZDR enforcement is available only on Pro and Enterprise: `zeroDataRetention: true` filters every route and fallback to providers with a verified ZDR agreement. Without this flag, Gateway does not route based on provider retention policy ([ZDR](https://vercel.com/docs/ai-gateway/security-and-compliance/zdr)).

Per-request ZDR has no additional charge on Pro/Enterprise; team-wide ZDR costs $0.10 per 1,000 successful requests. Hobby is ineligible for both. BYOK keys are skipped under ZDR unless the customer marks them compliant and takes responsibility for the underlying provider agreement ([ZDR pricing and BYOK](https://vercel.com/docs/ai-gateway/security-and-compliance/zdr#pricing)).

Provider prompt caches live at the provider, and their ZDR compliance depends on that provider. Some provider/model features may be excluded from an otherwise ZDR policy, so the docs require reading the current provider policy rather than assuming a model-level label covers every tool ([ZDR caching and provider policies](https://vercel.com/docs/ai-gateway/security-and-compliance/zdr#caching-and-zero-data-retention)).

AI Gateway Logs list every request with model, provider, usage, cost, timing, authentication, and routing. Routing-attempt details are retained for 30 days; older request rows remain but lose those details. The current Logs documentation describes request metadata and provider responses but does not document retained prompt or completion transcript content ([AI Gateway Logs](https://vercel.com/docs/ai-gateway/observability-and-spend/logs)).

Trace Drains forward an OpenTelemetry trace for every Gateway request and are Pro/Enterprise only. Prompt caching and trace export are observability/storage surfaces, not stateless model execution by themselves ([Trace Drains](https://vercel.com/docs/ai-gateway/observability-and-spend/trace-drains), [AI Gateway pricing](https://vercel.com/docs/ai-gateway/pricing#trace-drains)).

### Retention boundary and unknown

The official contract distinguishes two retention boundaries. Vercel says the Gateway itself permanently deletes prompts and responses after completion; its Logs page documents retained operational metadata, not prompt/response transcripts. Upstream providers are separate: by default the Gateway does not route based on provider retention policy, and Hobby cannot request provider-level ZDR enforcement. The current docs therefore support “no prompt content retained by Vercel AI Gateway,” but not “every upstream provider retains nothing” on Hobby.

### Architectural implications

- Vercel Hobby AI Gateway is unresolved if the product requires enforceable provider-level ZDR for health prompts. The Gateway's own no-retention promise does not extend that enforcement to upstream providers on Hobby.
- A decision is required among a Vercel paid plan with per-request ZDR, a directly contracted provider whose official policy meets the requirement, or excluding sensitive data from model calls. This note does not select one.
- Keep the AI layer stateless in product code: build a minimum prompt from authoritative records, make one request, validate the result, and persist only the product-owned result and provenance.
- Avoid provider prompt caching unless its retention contract is verified, and avoid trace drains, third-party tracing wrappers, verbose SDK logging, and prompt-bearing exception messages for sensitive calls. Pass opaque request IDs—not health content—in logs.
- Validate the exact model/provider/tool combination at implementation time; ZDR support is routing- and feature-dependent.

## Neon Free Postgres

### Verified capabilities — Checked 2026-08-31

Neon Free currently includes 100 projects, 10 branches/project, 100 CU-hours/project/month, autoscaling up to 2 CU (approximately 8 GB RAM), 0.5 GB storage/project, and 5 GB/month of public network transfer shared account-wide across Neon products. One CU is approximately 4 GB RAM ([Neon plans](https://neon.com/docs/introduction/plans)).

Free compute always suspends after five minutes of inactivity and this cannot be disabled. A 0.25 CU compute can therefore run for about 400 active hours from the 100 CU-hour allowance; all branch computes count against the project allowance ([Neon compute and scale-to-zero](https://neon.com/docs/introduction/plans#compute)).

The Free recovery window is six hours of Postgres change history, capped at 1 GB, for instant restore, Time Travel, and historical branching. Free also permits one manual snapshot; automated backup schedules are paid-plan only. A deleted whole project can separately be recovered through API/CLI for seven days ([history window](https://neon.com/docs/introduction/history-window), [snapshots](https://neon.com/docs/introduction/plans#snapshots), [project recovery](https://neon.com/docs/manage/projects#recover-a-deleted-project)).

Neon's built-in PgBouncer runs in transaction mode. The pooled endpoint accepts up to 10,000 client connections, but active backend transactions remain bounded by a per-user/per-database pool of 90% of the compute's `max_connections`; at 0.25 CU, Postgres has 104 total connections with seven reserved. Session-level `SET`, `LISTEN`/`NOTIFY`, SQL-level `PREPARE`, and session advisory locks do not work through transaction pooling ([connection pooling](https://neon.com/docs/connect/connection-pooling)).

Free has one day of monitoring history, community support, no uptime SLA, no metrics/log export, and no protected-branch feature. The absence of Free-plan HIPAA features is not a blocker under the settled constraints ([Neon plans](https://neon.com/docs/introduction/plans)).

### Unavailable or insufficient for an assumed production contract

- The 0.5 GB continuous storage ceiling is small for normalized health data plus durable job history if raw payloads or large AI artifacts are stored in Postgres.
- Six-hour PITR and one manual snapshot are not a conventional automated backup policy.
- Mandatory scale-to-zero introduces wake latency and means persistent worker connections cannot be assumed.
- Free has no uptime SLA, protected branches, automated backup schedules, or operational support beyond community support.

### Architectural implications

- Neon Free is a candidate for the server-authoritative Postgres record, not an accepted decision. Measure representative normalized records, indexes, inbox/outbox growth, and audit retention before relying on the 0.5 GB ceiling.
- Put canonical domain data, provider cursors, tombstones, consent, inbox/outbox rows, idempotency keys, and result receipts in Postgres. Store large raw exports and media in object storage with references from Postgres.
- Use the pooled URL from Functions with small client-side pools and short transactions. Use direct connections for migrations, backup tooling, `LISTEN`/`NOTIFY`, and session-dependent operations.
- A one-row transactional outbox written in the same transaction as each domain change provides the durable handoff that Functions, Cron, and Workflows do not individually guarantee.
- Establish an independent backup/export decision before treating Free as authoritative. A single manual snapshot plus six hours of history is recovery assistance, not sufficient long-horizon protection.
- Do not copy production health data into Neon preview branches. Preview branches should use synthetic or irreversibly sanitized data to preserve the settled no-preview-data constraint.

## Auth0 Free passkeys

### Verified capabilities — Checked 2026-08-31

Auth0 Free includes up to 25,000 monthly active users, one custom domain, passwordless authentication, and passkeys. The pricing page says custom domains require credit-card verification ([Auth0 pricing](https://auth0.com/pricing)).

Auth0 supports passkeys on database connections through Universal Login for web, embedded login, and native iOS/Android APIs. A user can register at most 20 passkeys. Existing passwords remain valid unless the database connection separately disables them ([passkeys](https://auth0.com/docs/authenticate/database-connections/passkeys)).

Native Passkey APIs require a custom domain, a configured relying-party ID, the Passkey grant, and platform association settings. Auth0 hosts the Apple association file after the iOS Team ID and App ID are configured. A shared relying-party ID can make the same passkey usable across native and web applications in the same domain scope ([Passkey APIs](https://auth0.com/docs/authenticate/database-connections/passkeys/passkey-apis)).

Auth0 expressly requires an alternative authentication method such as email or phone; passkey-only authentication is unsupported. Email OTP, phone OTP, or password can be configured as fallback. Native passkey registration during sign-up is not supported when the same connection requires SMS or email OTP verification ([passwordless database connections](https://auth0.com/docs/authenticate/database-connections/passwordless-authentication-for-db-connect), [Passkey APIs](https://auth0.com/docs/authenticate/database-connections/passkeys/passkey-apis#signup-flow)).

Synced passkeys can survive loss of one originating device, and cross-device QR authentication can bridge ecosystems. These are credential-provider/device capabilities, not an Auth0 guarantee that every lost-device scenario is recoverable ([passkeys](https://auth0.com/docs/authenticate/database-connections/passkeys), [cross-platform passkeys](https://auth0.com/docs/authenticate/database-connections/passkeys/passkey-apis#move-users-between-platforms)).

The current Free Authentication API limit is 300 requests/minute, with narrower per-endpoint and per-user/IP limits for token, login, passwordless-code, and recovery operations ([Free rate limits](https://auth0.com/docs/troubleshoot/customer-support/operational-policies/rate-limit-policy/rate-limit-configurations/free-public)).

### Contradiction and recovery boundary

The settled “passkeys” constraint is compatible only if it means passkeys are the preferred authentication method. It is incompatible with a literal passkey-only account: Auth0 requires a fallback method. The official docs do not describe a separate administrator-independent account-recovery guarantee for a user who loses all passkeys and the fallback channel.

### Architectural implications

- An ADR must choose Universal Login versus embedded/native Passkey APIs, the relying-party ID, and the fallback/recovery method.
- For the lowest operational risk, passkeys can remain primary while a tightly controlled email OTP or another documented factor handles recovery. That is a candidate interpretation, not an accepted product choice.
- Native signup creates a design tension: the connection must provide a fallback, but required email/SMS OTP verification on that same connection blocks native passkey registration during signup. Enrollment after another verified login is a documented alternative.
- Treat the custom domain and RP ID as long-lived identity infrastructure. Changing the RP ID can strand existing credentials, and using an overly broad parent domain enlarges the trust boundary.

## Cloudflare R2

### Verified capabilities — Checked 2026-08-31

R2 Standard's monthly free tier includes 10 GB-month of storage, 1 million Class A operations, 10 million Class B operations, and free direct Internet egress. Delete-object, delete-bucket, and abort-multipart operations are free. The free tier applies only to Standard storage, not Infrequent Access ([R2 pricing](https://developers.cloudflare.com/r2/pricing/)).

Standard has no minimum storage duration, retrieval charge, or egress charge. Infrequent Access has a 30-day minimum billable duration and retrieval fees; deleting, replacing, or moving an object earlier still incurs the 30 days. There is no minimum object size ([storage classes](https://developers.cloudflare.com/r2/buckets/storage-classes/)).

Lifecycle rules can delete objects after an age or date, transition Standard objects to Infrequent Access, and abort incomplete multipart uploads. R2 applies lifecycle deletion around the expiration time, typically within 24 hours; configuration changes can take longer for existing objects. Buckets have a default rule that aborts incomplete multipart uploads after seven days ([object lifecycles](https://developers.cloudflare.com/r2/buckets/object-lifecycles/)).

Lifecycle rules are prefix-scoped and limited to 1,000 rules/bucket. If an expiration and class transition fall within the same 24-hour period, deletion wins. Lifecycle rules cannot transition an Infrequent Access object back to Standard, although a copy operation can change the class ([object lifecycles](https://developers.cloudflare.com/r2/buckets/object-lifecycles/), [storage classes](https://developers.cloudflare.com/r2/buckets/storage-classes/)).

R2 documents eleven-nines annual durability for both storage classes. This is object durability, not an application availability or backup-restorability guarantee ([storage classes](https://developers.cloudflare.com/r2/buckets/storage-classes/)).

### Architectural implications

- R2 is a candidate for raw imports, exports, or backup objects when explicit lifecycle enforcement and a clear free allowance outweigh the extra vendor boundary.
- Use Standard while within the free tier unless a measured retention/access pattern justifies Infrequent Access; IA has no free allowance and can cost more for short-lived or frequently read data.
- Lifecycle delay means the product should mark records deleted immediately and treat physical deletion as asynchronous, with an auditable cleanup ledger.
- Free R2 egress removes one storage-side cost, but Vercel Function transfer/compute and cross-provider latency still need measurement.
- Choosing R2 over Vercel Blob requires an ADR scoped to an object class; it does not imply moving the frontend, Functions, Postgres, or AI layer off Vercel.

## Cross-platform architectural implications

1. Keep the canonical health/fitness model and durable inbox/outbox in Postgres. Vercel Functions execute bounded work; Workflows may coordinate retries; Cron reconciles. None should be the sole record.
2. Use opaque IDs at orchestration and observability boundaries. Health payloads should move only between authenticated application code, Postgres, private object storage, and an explicitly approved AI provider.
3. Preview must be a separate data plane, not merely a separate deployment URL: synthetic Postgres data, a separate or disconnected object store, separate Auth0 configuration where needed, and no production AI credentials.
4. Vercel Hobby AI Gateway cannot enforce provider ZDR. ADR 0021 resolves the design with a
   fail-closed, dated provider/model eligibility gate.
5. Auth0 Free requires a fallback. The identity contract selects Universal Login, primary passkeys,
   email OTP fallback, and one long-lived RP boundary.
6. Neon Free is cost-compatible but recovery-light. The accepted personal-project policy uses Neon
   recovery plus occasional encrypted R2 snapshots and measured upgrade gates.
7. The object-storage contract assigns Vercel Blob to short-lived staging and R2 to the indefinite
   encrypted source archive.
8. The architecture selects application-level AES-256-GCM envelope encryption with versioned
   secrets; Vercel KMS signs device tokens only.

## Pre-release verification still required

The design decisions above are closed. Implementation must still:

- capture a dated provider/model eligibility record before sensitive prompts;
- recheck the Workflow public-beta contract and confirm opaque-only inputs/results;
- measure Neon, Blob, and R2 capacity against the accepted upgrade gates;
- verify Auth0 custom-domain, relying-party, passkey, and email-OTP behavior;
- exercise Blob-to-R2 archival, deletion evidence, and key-version recovery; and
- prove that production health resources and credentials are absent from Preview and that
  representative failures emit no sensitive runtime, Workflow, or AI Gateway log content.
