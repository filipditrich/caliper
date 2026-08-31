# Current system

This is the authoritative baseline the future product is intended to replace. It describes the
current [`fitness`](../../fitness) workspace and this repository's iOS app as inspected on
2026-08-30.

## Daily workflow

1. Filip asks a chat-based agent for a briefing.
2. The agent reads Whoop recovery and sleep data together with the current Markdown plan.
3. The agent prescribes or refines the day's workout.
4. Filip trains while Whoop records the activity.
5. Filip reports sets, reps, loads, deviations, and subjective feedback in chat.
6. The agent writes a session file, matches Whoop and Strava records, updates the existing Strava
   activity, and prepares a manual Whoop Strength AI paste.
7. The agent compares plan versus actual and discusses progression or drift.

There is no product UI, live workout state, current-set model, rest timer, adjustment record, or
mid-workout interaction mechanism. Chat is the interface and Markdown is the working memory.

## Current sources of truth

| Concern | Current authority |
| --- | --- |
| Athlete goals, constraints, preferences, equipment, injury cautions | `fitness/athlete/profile.md` |
| Current program and prescriptions | `fitness/plans/current.md` |
| Completed exercise-level history | `fitness/sessions/` |
| Working loads and summarized metrics | `fitness/athlete/numbers.md` |
| Body-composition snapshot | `fitness/athlete/caliper-body.json` |
| Durable decisions | `fitness/athlete/decisions.md` |
| Unresolved questions | `fitness/athlete/open-threads.md` |
| Nutrition rules | `fitness/athlete/nutrition.md` plus external office files |
| Recovery, sleep, heart rate, strain, activity occurrence | Whoop |
| Public activity feed and broader activity history | Strava |

The current system makes an important distinction: an exercise-level training session, a wearable
activity occurrence, and a published Strava activity are related records, but they are not the same
thing.

## Integration boundaries

### Whoop

- The supported API supplies recovery, sleep, cycles, workout summaries, and profile data.
- Strength Trainer exercise sets are not exposed and exercise writes are unavailable.
- The current workaround generates text for manual entry through Whoop Strength AI.
- Whoop normally creates the activity that it subsequently publishes to Strava.
- Unofficial or reverse-engineered writes are explicitly forbidden by the current workflow.

### Strava

- The current integration reads history/load and updates an existing activity's metadata.
- Creating a second activity while Whoop-to-Strava publishing is active would produce duplicates
  and is forbidden.
- Matching is best-effort using date and overlapping start time; external identifiers are not
  available for every historical session.

### Apple Health and Caliper

- The fitness workspace has no direct HealthKit integration.
- Caliper is an iPhone-only, read-only bridge for body mass, body-fat percentage, and lean mass.
- It atomically exports a rolling 30-day JSON snapshot that is moved manually into the fitness
  workspace.
- It does not export workouts, heart rate, steps, or other Apple Health data.
- Caliper has no server, cloud sync, AI, workout planning, or coaching interface.

## Data-model gaps to resolve

- Plans and completed sessions are prose-heavy Markdown rather than stable machine contracts.
- Plans, blocks, sessions, and exercises have no stable identifiers.
- Exercise names and units are inconsistent and have no canonical exercise identity.
- Strength and cardio results use different, partly free-form representations.
- There is no explicit lifecycle from proposed through scheduled, active, adjusted, completed,
  reconciled, and published.
- Plan deviations and mid-workout decisions are not first-class records.
- Derived summaries duplicate session facts and require manual upkeep.
- External activity matching and publication completion are separate, incompletely represented
  states.
- HealthKit body-composition samples lack stable sample identity, grouped weigh-ins, and rich
  provenance in the current export.

## Existing safety and coaching constraints

- Readiness may reduce training volume; illness or extreme exhaustion may produce a recovery day.
- The workflow should not chase Whoop Strain as a target.
- Pain above roughly 3/10, instability, catching, or altered movement stops or changes a movement.
- The assistant must not diagnose the prior knee injury or invent medical corrective programs.
- Athlete-specific constraints take precedence over generalized training literature.
