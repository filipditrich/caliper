# Process integrations through a durable inbox and outbox

Provider notifications and Caliper uploads enter a durable inbox, acknowledge quickly, and run as
idempotent background work with scheduled overlap reconciliation. External publication runs through
a durable outbox with retry and repair state. Direct synchronous mutation would make one webhook or
client request the only copy of pending work and cannot safely handle the providers' documented
duplicates, omissions, late corrections, and transient failures.

Neon PostgreSQL holds the authoritative inbox/outbox and receipts. Vercel Workflows executes
retries using opaque record IDs, while one daily Vercel Cron run sweeps stranded work and reconciles
providers. This accepts Workflows' current maturity ambiguity because the executor is replaceable
without losing canonical work state.
