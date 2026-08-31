# Prefer Vercel and free-tier services

The personal first version will host its frontend and every suitable supporting responsibility on
Vercel's personal tier, adding GCP, Cloudflare, or paid infrastructure only when a concrete
capability, durability, security, or quota requirement justifies it. A single GCP boundary would
simplify security and operations, but its paid always-on services are disproportionate before a
one-athlete product proves its workflow. This cost-first decision requires strict production and
preview separation and does not permit sensitive data to be placed in an unsuitable free service.

The initial stack is Vercel Hobby for Next.js, bounded Functions, Workflows, daily Cron, private
Blob, signing KMS, and AI Gateway; Neon Free PostgreSQL for the canonical record; Auth0 Free for
passkey-first identity with its required fallback; and Cloudflare R2 for independent encrypted
backups. PostgreSQL remains the durable work record, Workflows carries opaque IDs only, and each
service has an explicit upgrade or replacement trigger rather than being assumed adequate forever.
Approximately €25 per month is a preference for the completed personal system, not a hard runtime
cap; quality or reliability may justify deliberate higher spend.

The implementation-facing lifecycle, isolation, deletion, and capacity gates for Blob, R2, and
Neon are defined in the [object-storage contract](../object-storage.md).
