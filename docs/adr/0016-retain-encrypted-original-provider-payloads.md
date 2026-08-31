# Retain encrypted original provider payloads

Every original WHOOP response, Caliper upload, and other provider transport payload will remain
encrypted in the R2 source archive until explicitly deleted, while PostgreSQL stores immutable
normalized observations, provenance, hashes, and archive references. A bounded retention period
would reduce duplicate sensitive data and storage growth, but indefinite source evidence preserves
the ability to reprocess, repair, and verify imports as schemas and product understanding evolve.

Private Vercel Blob is only a recoverable ingress stage. The product acknowledges a payload after
encrypted staging and a durable PostgreSQL receipt, copies the same ciphertext to R2, verifies it,
and only then deletes staging. Explicit deletion uses an auditable asynchronous cleanup ledger.
The full protocol and measured upgrade triggers are in the
[object-storage contract](../object-storage.md).
