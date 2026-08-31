# Fitness-workspace migration mapping

**Status:** Phase 1 one-off migration contract

The importer targets the workspace shape inspected on 2026-08-30. It is a reviewed, versioned
adapter for Filip's current files, not a general Markdown ingestion framework.

## Source manifest

| Source | Destination | Required treatment |
| --- | --- | --- |
| `athlete/profile.md` | Athlete, Training goals, Coaching constraints, equipment/preferences, Memory document | Structured keys map explicitly; narrative coaching notes map to reviewed Memory sections |
| `plans/current.md` | current Training block/week/session plan, Prescriptions, progression rules | Preserve source order, dates, modality, groups, cues, targets, unresolved text, and source reference |
| `plans/archive/*.md` | historical plan revisions or migration evidence | Import only parseable dated plans; otherwise retain as linked evidence |
| `sessions/*.md` except `_template.md` | Training sessions, opened plan reference, Performance records, feedback, handoff state | One source file creates at most one Training session and Performance record |
| `athlete/numbers.md` | derived-metric candidates and reviewed source notes | Never import summaries as Provider observations or overwrite session facts |
| `athlete/decisions.md` | structured accepted constraints/rules where unambiguous; otherwise Memory `coaching notes` | Preserve original wording and source line |
| `athlete/open-threads.md` | Memory `open hypotheses` plus unresolved migration items | Never promote an unresolved statement into a fact |
| `athlete/nutrition.md` | Memory `preferences`, `coaching notes`, and `open hypotheses` | Phase 1 creates no Intake entries or presets |
| `athlete/caliper-body.json` | legacy Provider observations | Preserve source/type/time/value/unit; missing UUID/device remains explicit legacy provenance |
| external office nutrition files | excluded source manifest entries | Report as unavailable; do not block Phase 1 if their guidance is represented in `nutrition.md` |

Every selected path, SHA-256 hash, byte size, and parser version is recorded before parsing.
Unselected files appear in the report with a reason.

## Parsing rules

- YAML-like list keys and Markdown headings are recognized only by the explicit parser version;
  unknown headings/keys remain linked evidence.
- Local dates and times use the Athlete's `Europe/Prague` timezone unless the source has an offset.
  Missing start time or duration remains unknown.
- `status: done` creates a finalized imported Performance record; `planned` creates a planned
  Training session; `skipped` records an abandoned/skipped result without inventing performance.
- `PENDING`, blank, or absent provider IDs create unresolved matching state, never a literal ID.
- Planned prose is retained as source evidence and decomposed only where the parser has an explicit
  exercise/prescription rule.
- Actual-result table rows preserve set order, original text, repetitions, load, side/per-hand
  semantics, bodyweight markers, and notes. A conversion to canonical quantity retains the source
  value and unit.
- Coach notes and drift are imported as attributed review notes, not as performed facts.
- Checklist state maps independently to product save, manual WHOOP handoff, and Publication-route
  state.

## Exercise identity

The migration ships with a reviewed alias table generated from every plan and session name. Exact
canonical names and accepted aliases map to stable Exercise IDs. Equipment, angle, grip, stance,
side, or another coaching-relevant difference becomes an Exercise variant where the domain model
requires it.

The importer never fuzzy-merges. Unknown or ambiguous names become blocking review rows with source
context and candidate identities. Resolution may map to an existing Exercise, create a new
Exercise/variant, or preserve the row as rejected evidence.

## Derived and duplicate data

Session rows are the authority for historical performed sets. `athlete/numbers.md` and plan
progression prose may propose Derived metrics but cannot create duplicate Performance facts.
Duplicate-looking body-composition samples are all retained; Weigh-ins are derived later.

A source record identity is deterministic from parser version, normalized relative path, and the
record's stable source key or source span. Re-running the same parser over identical source hashes
is a no-op. A changed file creates a new staged import run and visible diff.

## Review surface and commit

**Settings → Migration review** owns:

- source counts and exclusions;
- destination counts;
- rejected rows;
- Exercise aliases and ambiguity resolutions;
- unresolved dates, units, provider IDs, and contradictory values;
- Memory-document preview;
- plan/session/Performance preview; and
- final Core-record diff.

Every blocking ambiguity must be resolved or explicitly rejected with a reason. Commit is one
transactional import command keyed by import-run ID. The report, source hashes, parser version,
decisions, counts, and object references remain as migration evidence.

## Acceptance fixtures

The real dry run must account for every manifest file and demonstrate:

- current Athlete profile, goals, constraints, equipment, and preferences;
- the full current plan and all session files;
- stable Exercise identities across plan and result spellings;
- preserved missing/ambiguous values without fabricated defaults;
- nutrition guidance in Memory with no Intake entries;
- legacy body-composition samples without destructive deduplication; and
- identical second-run counts with no duplicate durable records.
