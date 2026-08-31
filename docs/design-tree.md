# Design tree

This tree tracks every material product and architecture decision and prevents downstream choices
from being answered before their prerequisites. A branch is complete only when its decisions are
recorded in the product specification, domain language, architecture, or an ADR as appropriate.

## Root: product intent

- **Settled:** Replace the local fitness workspace as the daily operating environment.
- **Settled:** Design for one athlete first; multi-user productization is later work.

## Settled: Round 1 operating model

1. **Health boundary:** training, recovery, and wellbeing; not medical care
2. **Primary interaction:** assistant-led home with dashboard, planner, and live-workout modes
3. **Canonical record:** one product record, importing the current workspace
4. **External source roles:** WHOOP and HealthKit as permitted sources; Strava isolated from AI
5. **AI authority:** durable changes require approval; pre-approved live rules are the exception
6. **Product surfaces:** web first; native iPhone only after the experience is understood
7. **Replacement threshold:** no normal-week dependence on Markdown, folder agents, manual CLIs,
   ID reconciliation, or manual Caliper transfer

## Settled in Round 2

8. **Training modalities:** strength, running, other endurance/cardio, mobility, and recovery are
   first-class; the initial live workout may optimize for strength
11. **Medical and safety boundary:** athlete-supplied health context becomes coaching constraints,
   never diagnosis or treatment
12. **Competing goals:** multiple time-bounded goals, one current emphasis, explicit priorities,
   and hard safety constraints
13. **Daily rhythm and proactivity:** weekly review, morning briefing, pre-workout, live workout,
   and post-workout workflows with controlled prompts
14. **Conversation and memory:** one assistant across multiple persistent conversations; durable
   facts are correctable, with the narrative boundary superseded by Q53's Memory document
15. **Core-record history:** stable identities and retained material revisions with reasons
16. **Migration and portability:** one-time validated import, read-only source archive, documented
   JSON, and human-readable Markdown export
17. **HealthKit during web-first:** Caliper becomes an automatic bridge and is later absorbed by the
   native iPhone product
19. **Conflicts, corrections, and freshness:** preserve provenance and versions, link records,
   expose freshness, and provide manual repair
20. **Action permission matrix:** autonomous analysis and drafts, confirmation for durable or
   external actions, and explicit forbidden actions
21. **Web workout resilience:** desirable but not a release or replacement condition

22. **Health-signal inclusion policy:** catalogue broadly, but ingest only explicitly authorized
   signals with defined purpose, semantics, provenance, freshness, and privacy treatment
23. **Nutrition tracker depth:** manual calories, protein, carbohydrates, fat, and water with
   reusable personal presets; defer the global food-product surface
24. **WHOOP and Strava output:** WHOOP initially records physiology and publishes to Strava; the
   product owns detailed results and may later replace publication through an approved isolated
   adapter

## Settled in Round 3

25. **Signal catalogue and history depth:** import full available history when a target category is
   enabled; Phase 1 enables WHOOP, accepted HealthKit types, and athlete-reported signals while
   importing nutrition guidance into Memory
26. **Canonical data authority and operating topology:** encrypted server-authoritative core with
   bounded client caches
27. **AI-provider disclosure and consent:** separate revocable consent, minimum task context, and a
   disclosure ledger
28. **Retention, disconnection, and deletion:** retain until explicit deletion; separate
   disconnection from history deletion; best-effort encrypted backups have no formal expiry
29. **Coaching evidence and uncertainty:** constraints and clinician instructions first, then
   personal evidence and accepted decisions, then general guidance

## Settled in Round 4

30. **Deployment posture and data region:** familiar managed cloud infrastructure, authenticated
   public HTTPS, no home/VPN dependency, and no residency requirement
31. **Owner identity and device trust:** one passkey-protected owner plus paired, revocable,
   device-scoped native credentials
32. **Core persistence and history strategy:** relational current projections, append-only
   material revisions, and immutable provider observations without full event sourcing
33. **Assistant runtime authority:** product-owned context, memory, tools, approvals, and
   deterministic commits; models are non-canonical
34. **Integration execution and reconciliation:** durable inbox, idempotent jobs, overlap
   reconciliation, and durable publication outbox

## Settled in Round 5

35. **Production platform boundary:** Vercel-first and free-tier-first; use GCP, Cloudflare, or paid
   services only for a concrete unmet requirement

## Settled in Round 6

36. **Canonical database:** Neon Free PostgreSQL
37. **Authentication provider:** Auth0 Free with passkeys and required controlled fallback
38. **Object storage and independent backups:** private Vercel Blob for active encrypted objects;
   Cloudflare R2 for independent encrypted backups
39. **Durable work on the free tier:** PostgreSQL inbox/outbox, opaque-ID Vercel Workflows, and a
   daily Cron reconciliation sweep
40. **Encryption and signing keys:** application envelope encryption with versioned Vercel secrets;
   Vercel KMS only for asymmetric signing
41. **AI execution and routing:** AI SDK 7 and AI Gateway with separate upstream-provider review
42. **Operational observability:** payload-free Vercel telemetry and durable operational state in
   the product

## Settled in Round 7

43. **Budget and upgrade policy:** approximately €25/month preferred, observed rather than
   hard-capped
44. **Codebase and deployment shape:** one modular TypeScript monorepo using the portable Hub 2027
   Oxc, testing, and verification discipline
45. **Backup and recovery objectives:** no formal objectives; Neon recovery and occasional
   encrypted R2 snapshots
46. **Encryption-key lifecycle:** lightweight versioning and external recovery copy; rotate after
   compromise or explicit migration
47. **Raw payload retention:** retain every encrypted original provider payload until explicit
   deletion

## Settled in Round 8

48. **Model routing and fallback:** task-specific evaluated model policy with eligible fallbacks
49. **Conversation context assembly:** bounded initial context plus narrow domain read tools; never
   a whole-record dump or generic database access
50. **Memory update policy:** low-risk derived summaries may update with provenance and expiry;
   material or sensitive memory changes require confirmation
51. **Approval state machine:** persisted proposal, approval, stale-state check, deterministic
   execution, and outcome
52. **Safety enforcement:** deterministic controls before and after inference and before mutation

## Settled in Round 8 memory clarification

53. **Memory document boundary:** one versioned raw Markdown document per Athlete for narrative
   memory; operational and safety-critical domain records remain structured

## Settled in Round 9

54. **Planning hierarchy:** goals, optional blocks, optional Athlete-local weeks, and sessions
55. **Training-session lifecycle:** independent planning, execution, provider-link, and publication
   axes
56. **Exercise identity and modality structure:** stable Exercises and variants with
   modality-specific item contracts
57. **Health observations and weigh-ins:** preserve every sample and derive grouped Weigh-ins
58. **Nutrition entries and presets:** entries snapshot versioned preset values
59. **Memory-document shape:** raw Markdown with stable headings and append-only revisions
60. **Goal and constraint applicability:** time-bounded goals and explicitly scoped hard
   constraints

## Settled in Round 10

61. **Planned versus performed:** immutable opened plan revision and separate Performance record
62. **Finalization and corrections:** editable active draft, finalized material revision, and
   reasoned later corrections
63. **Time and units:** UTC plus IANA timezone, canonical SI quantities, kcal nutrition, and
   preserved source units
64. **Exercise catalogue and aliases:** product-owned stable identities, aliases, variants, and
   review for ambiguous imports
65. **Derived metrics:** versioned recomputable projections linked to source revisions

## Settled in Round 11

66. **Weekly planning:** versioned proposal based on goals, availability, performance, recovery,
   constraints, and explicit approval
67. **Morning briefing:** concise readiness, freshness, today's plan, constraints, and one relevant
   action
68. **Pre-workout check:** only changed energy, pain, time, equipment, and context, followed by
   approved adjustments
69. **Live workout:** focused current item, quick durable logging, timers, controls, and optional
   non-blocking AI
70. **Post-workout review:** plan-versus-actual, feedback, correction, immediate finalization, and
   asynchronous external work
71. **Conversation workflow:** searchable named threads using narrow tools and focused surfaces
72. **Dashboard and insights:** today's actions, weekly progress, relevant trends, approvals, and
   repair state

## Settled in Round 11 external recording and publication clarification

73. **External-recorder plan:** session-specific expected recorders and exactly one Publication
   route with duplicate warnings
74. **WHOOP completion handoff:** optional copy-ready manual Strength AI handoff after product
   finalization
75. **Strava completion route:** WHOOP-to-Strava initially, with manual repair help and a later
   isolated direct publisher
76. **Apple Watch verification:** Caliper ingests HealthKit Workout records and never writes a
   duplicate

## Settled in Round 12

77. **Primary navigation:** Assistant-led home with Today, Plan, History, Nutrition, and focused
   Train surfaces
78. **Live-workout interaction state:** one resumable Performance record moving through ready,
   active, paused, reviewing, completed, or abandoned
79. **Notifications and quiet hours:** opt-in briefing/workout reminders, local timer alerts, and
   actionable failures only
80. **Web device roles:** phone-first execution and capture, desktop-first planning and analysis,
   one responsive PWA
81. **Failure and synchronization visibility:** contextual pending state plus persistent Sync and
   issues

## Settled in Round 13

82. **Strength-set contract:** optional progressive-detail fields with minimal required execution
83. **Endurance and cardio contract:** structured segments without duplicating wearable telemetry
84. **Mobility and recovery contract:** lightweight completion, symptom, and note fields
85. **Exercise grouping:** sequence, superset, and circuit groups with direct navigation
86. **Rest timer:** prescription default, resumable and skippable, actual rest when used
87. **Adjustments during execution:** immediate recorded Athlete changes and approved Assistant
   proposals
88. **Subjective feedback and pain:** optional routine feedback and threshold-triggered safety flow

## Settled Phase 1 purpose

89. **Daily workflow replacement:** replace external AI chats for planning, provider-grounded
   discussion, result tracking, external handoff, and durable memory before exposing broad product
   depth

## Settled in Round 14

90. **Phase 1 surfaces:** Assistant, Today, Plan, Train, basic History, and secondary
   Memory/Integrations
91. **Phase 1 Assistant workflows:** briefing, plan discussion, narrow data tools, result capture,
   workout help, review, and Memory patches
92. **Phase 1 workout logging:** straightforward strength-first UI and basic other-modality results
93. **Phase 1 provider scope:** automatic WHOOP and Caliper/HealthKit, optional WHOOP handoff, and
   existing WHOOP-to-Strava
94. **Phase 1 migration:** one purpose-built full fitness-workspace import with ambiguity report
95. **Phase 1 deferrals:** nutrition tracker, advanced insights/notifications/offline/cardio,
   direct Strava, native iPhone UI, multi-user, and complex configuration
96. **Phase 1 acceptance bar:** two normal weeks without external AI chat, operational Markdown,
   provider CLIs, manual IDs, or Caliper transfer

## Settled in Round 15

97. **Module interfaces:** deep Identity, Core record, Workout, Memory, Assistant, Integration, and
   Durable-work modules
98. **Phase 1 Assistant tools:** narrow task reads and proposal tools, no generic access or direct
   mutation
99. **Phase 1 screen contracts:** one primary home for Assistant, Today, Plan, Train, History, and
   Settings concerns
100. **Migration contract:** hashed staged input, stable identities, ambiguity report, preview diff,
   and idempotent reviewed commit
101. **Verification contract:** module, provider, database, browser, migration, security, and retry
   tests before the human pilot

## Settled in Round 16

102. **Implementation sequence:** seven vertical slices from foundation through acceptance pilot
103. **Environment contract:** synthetic local/preview resources and production-only real data
104. **Cutover and rollback:** reviewed import and read-only cutover without normal dual-write
105. **Release gates:** complete technical, isolation, migration, provider, security, and smoke
   checks
106. **Docs-ready terminal condition:** closed Phase 1 decisions, explicit deferrals, and a clean
   final audit

## Terminal state

No Phase 1 design question remains open. Later native, offline, direct-Strava, advanced nutrition,
advanced insight, and multi-user branches are explicitly deferred in
[Phase 1](./phase-1.md). The completed final audit is recorded in
[Open decisions](./open-decisions.md). Final shared understanding was confirmed on 2026-08-31.
