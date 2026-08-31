# Health and fitness assistant

These documents live in the Caliper repository. The shipping iOS slice-0 app is in the
[repo root](../README.md).

Personal web product that replaces Filip's local [`fitness`](../../fitness) workspace and the
daily chat-based coaching loop. It owns the plan, performed results, Memory document, and
provider-grounded Assistant conversation. WHOOP and Apple Health stay sources; Strava stays a
non-AI publication route.

**Status:** Docs ready. Discovery closed and confirmed on 2026-08-31.  
**Implementation:** Not started. Start from the [delivery plan](./delivery-plan.md).

## Phase 1

The first build replaces one complete training day, not the whole target product:

1. Brief today's readiness and plan.
2. Discuss it with narrow WHOOP, HealthKit, history, and Memory tools.
3. Confirm today's plan or an Assistant-proposed adjustment.
4. Check material changes and start the expected recorders (WHOOP / Apple Watch).
5. Log a strength-first workout in Train.
6. Review, finalize, and keep the product-owned Performance record.
7. Match the WHOOP aggregate and follow the WHOOP-to-Strava route.
8. Approve Memory-document patches that should persist.

Phase 1 surfaces are Assistant, Today, Plan, Train, basic History, and Settings. Nutrition
tracking, a Sync centre, push notifications, offline mode, direct Strava, and the native iPhone
product are designed and deferred.

Acceptance is two normal training weeks without external AI chat, operational Markdown, provider
CLIs, manual ID matching, or Caliper file transfer. Details are in [Phase 1](./phase-1.md).

## Architecture in brief

- One encrypted, server-authoritative Core record. Clients may cache; they are not parallel
  authorities.
- Vercel-first, free-tier-first: Next.js on Hobby, Neon Postgres, Auth0 passkeys, private Blob
  staging, Cloudflare R2 source archive, AI SDK through Gateway with a fail-closed provider
  data-policy gate.
- The product, not the model, owns context, tools, approvals, and commits.
- WHOOP is read-only. Caliper becomes the automatic HealthKit bridge, including Workout records.
- Strava API data never enters Assistant context.

Module interfaces, screens, tools, and verification are in
[Phase 1 architecture](./phase-1-architecture.md). The topology and provider boundaries are in
[Architecture](./architecture.md).

## Related work

| Workspace | Role |
| --- | --- |
| [`fitness`](../../fitness) | Current Markdown operating environment; one-time migration input |
| This repo | Slice-0 iOS HealthKit exporter; Phase 1 extends it into an automatic sync bridge |

## How to read the docs

Start here, then read in this order:

1. [Product specification](./product.md) — purpose, scope, and target versus Phase 1
2. [Phase 1](./phase-1.md) — daily loop, surfaces, deferrals, and acceptance
3. [Domain language](./CONTEXT.md) and [domain model](./domain-model.md)
4. [Workflows](./workflows.md) and [interaction](./interaction.md)
5. [Architecture](./architecture.md), [engineering](./engineering.md), and
   [Phase 1 architecture](./phase-1-architecture.md)
6. [Delivery plan](./delivery-plan.md)

Contracts and research sit next to those specs:

| Kind | Documents |
| --- | --- |
| Implementation contracts | [Identity](./identity-and-device-trust.md), [Assistant](./assistant-contracts.md), [WHOOP sync](./provider-sync.md), [Caliper sync](./caliper-sync.md), [object storage](./object-storage.md), [migration mapping](./migration-mapping.md) |
| Decisions | [ADRs](./adr/) · [accepted decision log](./open-decisions.md) · [design tree](./design-tree.md) |
| Evidence | [Current system](./current-system.md) · [integration research](./research/integration-capabilities.md) · [platform research](./research/platform-capabilities.md) |
