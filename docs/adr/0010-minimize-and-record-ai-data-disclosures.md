# Minimize and record AI data disclosures

Health-source authorization does not authorize model-provider processing. The product requires
separate revocable consent, assembles the minimum task-specific assistant context, excludes
credentials and unsupported signals, and records the data classes, provider, purpose, and action
for each disclosure. Bulk record uploads or provider-hosted memory would weaken purpose limitation,
make deletion difficult to verify, and surrender control of the canonical coaching context.

The initial runtime uses AI SDK 7 through Vercel AI Gateway. Gateway deletes prompt and response
content after each request, but Hobby cannot enforce zero retention at the upstream provider, so
only separately reviewed providers and models may enter the allowlist. A direct-provider adapter
remains available if Gateway's contract or capabilities become unsuitable.

[ADR 0021](./0021-gate-models-by-provider-data-policy.md) defines the per-model eligibility record
and the fail-closed behavior when no provider satisfies the data policy.
