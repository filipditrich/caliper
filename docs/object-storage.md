# Object-storage and source-archive contract

**Status:** Phase 1 contract

PostgreSQL owns metadata and durable state; private Vercel Blob is short-lived active staging;
Cloudflare R2 Standard is the indefinite encrypted source archive and lightweight snapshot
destination.

## Object classes

| Class | Canonical location | Lifecycle |
| --- | --- | --- |
| Raw WHOOP response or webhook | encrypted R2 source archive | retain until explicit deletion |
| Raw Caliper batch | encrypted R2 source archive | retain until explicit deletion |
| Active ingress object | private production Vercel Blob | delete only after verified R2 archive or rejected-ingress expiry |
| Generated export | private Vercel Blob | explicit short expiry recorded by the application |
| Encrypted database snapshot | R2 backup prefix | occasional, best effort; superseded snapshots may be deleted manually |
| Normalized records and object metadata | Neon PostgreSQL | canonical current/revision rules |

No health payload is stored in logs, workflow inputs/results, routes, browser caches, public objects,
or preview resources.

## Ingress and archival protocol

1. The authenticated Function validates size, top-level schema, and idempotency identity.
2. It computes a SHA-256 hash over the original bytes and envelope-encrypts them once with a fresh
   data key, nonce, authenticated metadata, and current key version.
3. It writes ciphertext to a production-only private Blob key that contains opaque IDs.
4. It commits the inbox receipt, hash, key version, Blob reference, and `staged` archive state in
   PostgreSQL.
5. Only after both object and receipt exist does ingress acknowledge durable acceptance.
6. Durable work copies the unchanged ciphertext to an opaque R2 source key, verifies byte count and
   ciphertext hash, records the R2 version/receipt, and moves state to `archived`.
7. A later idempotent cleanup deletes the staging Blob and records deletion completion.

An object written without a committed receipt is an orphan and an authenticated sweeper deletes it
after a bounded grace period. A receipt whose object write failed remains retryable and is never
normalized. Workflows carry only inbox/object IDs.

Normalization may begin from staged or archived ciphertext, but a source receipt is not complete
until R2 verification succeeds. Losing Vercel Blob after verified archival does not lose source
evidence.

## Deletion

Confirmed deletion immediately hides and marks the Core-record data and enqueues every known Blob,
R2, cache, and normalized-record target in a deletion ledger. Physical deletion is idempotent and
asynchronous; R2 lifecycle timing is not treated as immediate erasure. Completion records provider,
object version, attempt, and timestamp without retaining health content.

A non-sensitive tombstone may retain source identity/hash where required to prevent accidental
reimport. Provider disconnection alone does not delete archive objects.

## Environment isolation

Production Blob and R2 credentials exist only in the production Vercel environment. Preview uses a
separate private Blob store with synthetic fixtures and has no R2 source-archive credential.
Deployment fails closed when preview variables resolve to a production resource identity.

The release gate verifies in both Vercel project settings and a running preview that the default
Blob connection has not exposed the production store to Preview.

## Capacity and cost gates

Before pilot:

- record the current documented Blob allowance and test metering;
- estimate one year of WHOOP/Caliper raw bytes and R2 operation count;
- measure representative normalized rows, indexes, conversations, revisions, and inbox/outbox
  growth in Neon; and
- exercise the largest accepted Caliper batch below the Function request limit.

Alert at 70% of Neon's current storage allowance and 80% of R2's current free storage allowance.
Crossing an alert triggers a deliberate paid upgrade or storage redesign; it never silently drops,
compresses destructively, or expires accepted source evidence. Blob quota or missing lifecycle
support may shorten staging duration but cannot weaken the verified archive.

## Verification

Tests cover duplicate ingress, failed object write, failed database commit, orphan cleanup,
archive-copy retry, hash mismatch, staging deletion retry, source read/reprocess, explicit
multi-store deletion, unavailable R2, key-version read, preview isolation, and quota alerts.
