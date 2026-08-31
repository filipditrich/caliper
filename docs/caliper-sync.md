# Caliper synchronization contract

**Status:** Phase 1 contract and Caliper-repository dependency

Phase 1 extends Caliper from a manual rolling JSON exporter into the native HealthKit edge for body
mass, body-fat percentage, lean mass, and Workout records. This is a scoped change to the existing
Caliper repository, not an assumption that its current slice-zero behavior already satisfies
automatic synchronization.

## Device behavior

For each enabled HealthKit object type, Caliper:

1. installs an observer query at launch and requests background delivery;
2. persists the opaque anchored-query anchor locally;
3. runs an anchored query after observer notification, foreground refresh, initial pairing, and
   retry after unlock/network recovery;
4. queues additions and deletion tombstones durably on device;
5. uploads bounded batches; and
6. advances the local anchor only after the corresponding changes are durably queued locally.

The local upload queue is removed only after the backend acknowledges the batch. Replaying a batch
or rebuilding the server projection is safe. The current 30-day rolling export is not the sync
window: initial sync requests all history HealthKit makes visible, then anchors drive increments.

Caliper never interprets an empty read as proof that authorization was granted. It reports
`available`, `no_samples_visible`, `background_delayed`, `device_locked`, or `sync_error` when that
state can be known without violating HealthKit's privacy behavior.

## Transport

`POST /api/v1/caliper/batches` accepts HTTPS requests authenticated by the device contract in
[Identity and device trust](./identity-and-device-trust.md).

The versioned request contains:

- `schemaVersion`;
- `batchId`, unique per device;
- `generatedAt`;
- additions grouped by supported HealthKit type;
- deletion tombstones grouped by supported HealthKit type; and
- client status and app/version metadata without free-form health content.

Each addition contains the HealthKit UUID, object type, start/end timestamps, value/unit or Workout
summary fields, source revision, device metadata when present, and available external/sync metadata.
A tombstone contains object type and deleted HealthKit UUID plus available sync metadata. The
authenticated device identity is authoritative; a body-supplied device ID is rejected.

Requests stay below the platform request limit and use deterministic batch splitting. TLS protects
the request in transit. Before acknowledgement, the backend envelope-encrypts the original bytes,
writes the active object, commits an inbox row and object hash/reference in one recoverable
protocol, and schedules normalization by opaque inbox ID.

The response contains `batchId`, `acceptedAt`, durable receipt ID, object hash, and any
schema-level rejection. A `2xx` means durable acceptance, not completed normalization. Retriable
failures preserve the same `batchId`; a changed payload under an existing `batchId` is rejected.

## Identity, idempotency, and corrections

- Batch acceptance is unique on `(device_id, batch_id)`.
- A normalized object is unique on `(healthkit_object_type, healthkit_uuid)`.
- A replay with the same canonical payload hash is a no-op.
- A changed representation of the same UUID creates another immutable Provider-observation
  version and updates the current projection.
- A tombstone appends deletion evidence and marks the current projection deleted; it never erases
  prior provenance silently.
- Apple `HKMetadataKeySyncIdentifier` is retained when present but is not treated as a universal
  identity for objects authored by other applications.

## Workout scope

Phase 1 ingests the HealthKit Workout identity, activity type, start/end, duration, energy and
distance where present, source revision, device, and metadata needed for matching. It does not
ingest heart-rate series, routes, or arbitrary associated samples. It never writes a duplicate
Workout to HealthKit.

Workout matching uses time overlap, modality mapping, and source/device evidence. Ambiguous matches
enter repair state; they do not auto-merge.

## Freshness and failure visibility

Settings shows last device contact, last successful batch, last normalized observation by type,
pending/error state, and the limitation that device lock, operating-system scheduling, sideload
expiry, or revoked HealthKit access can delay data. Today and Train show only actionable stale-state
warnings.

The personal sideload profile's expiry is accepted for Phase 1 but must remain visible: an expired
build cannot satisfy the automatic-sync acceptance criterion until it is reinstalled.

## Verification

Captured fixtures cover initial history, incremental additions, tombstones, duplicate batches,
changed payloads, oversized splitting, unknown schema/type, revoked devices, lock/network recovery,
ambiguous Workout matching, and delayed normalization. The smoke test pairs a real Caliper install
and observes one body-composition sample and one Apple Watch Workout without manual file transfer.
