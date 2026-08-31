# Use Caliper as the web-phase HealthKit bridge

The web-first product will extend Caliper only enough to synchronize authorized HealthKit changes
automatically into the core record, removing the current manual JSON transfer without designing the
full iPhone experience prematurely. HealthKit has no server API, so excluding Apple Health would
fail the replacement goal while building the final native client now would violate the agreed
sequence. The eventual iPhone product will absorb this synchronization responsibility and retire
the standalone bridge.

The bridge adds HealthKit Workout ingestion alongside the existing body-composition types so the
product can verify and link Apple Watch recording. It does not write a duplicate HealthKit Workout
when Apple Watch already created one.

This requires a scoped Caliper-repository evolution: persisted anchored queries per enabled type,
addition and deletion queues, automatic authenticated batch upload, device pairing/revocation,
retry after lock/network recovery, and visible eventual-sync state. The versioned transport and
idempotency rules are defined in the [Caliper synchronization contract](../caliper-sync.md).
