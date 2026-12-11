<h1 align="center">Caliper</h1>

<h4 align="center">Personal health and fitness assistant — plus the iPhone HealthKit bridge</h4>

<p align="center">
  <img src="https://img.shields.io/badge/docs-ready-16a34a?style=for-the-badge" alt="Docs ready" />
  <img src="https://img.shields.io/badge/code-Slice%200%20Capture-0ea5e9?style=for-the-badge" alt="Slice 0 Capture" />
  <img src="https://img.shields.io/badge/source-WHOOP%20·%20Apple%20Health-111111?style=for-the-badge" alt="WHOOP and Apple Health" />
  <img src="https://img.shields.io/badge/stack-Next.js%20%7C%20SwiftUI%20%7C%20HealthKit-334155?style=for-the-badge" alt="Next.js SwiftUI HealthKit" />
</p>

This repository is the product home. Discovery is closed. The web assistant is specified and not
yet implemented. The shipping code today is the iPhone app: food logging shared with the Mac coach, and the
Apple Health body-composition export.

A _caliper_ is the instrument that measures composition. The product keeps that job and expands it:
WHOOP and Apple Health stay sources, the product owns the plan and performed results, and Strava
stays a non-AI publication route.

**Status:** Docs ready. Discovery closed and confirmed on 2026-08-31.  
**Implementation:** Not started. Start from the [delivery plan](./docs/delivery-plan.md).

## What is shipping now

The iOS app has two tabs, both synced through its iCloud Drive folder with the Mac coach in
[`../fitness`](../fitness).

**Food.** Today's calories and protein against 140–160 g, one-tap habits (creatine, caps, shake),
and logging of saved meals (portion ×0.25–3), library foods by grams, or typed-in numbers. The
library of foods, meals and habits is built with the coach on the Mac (`scripts/food.py`); the
phone reads it. Every entry is one JSON file, so the phone and the Mac never edit the same file.
Caliper mirrors the last 7 days of entries into Apple Health (energy, protein, carbs, fat).

**Body.** Xiaomi Home writes weight, body fat and lean mass to Apple Health; Caliper observes those
types in the background and re-exports `caliper-body.json` on every new sample.

```text
Mac coach (scripts/food.py) ──┐                    ┌── Caliper Food tab (iPhone)
                              ▼                    ▼
        iCloud Drive/Caliper/food/  library.json + log/<day>/<entry>.json
                                         │
                                         ▼  Caliper: on open, on file change, background refresh,
                                            and whenever a weigh-in wakes it
                              Apple Health (dietary samples, sync id per entry + nutrient)

Xiaomi scale ─► Xiaomi Home ─► Apple Health ─► Caliper observers ─► iCloud Drive/Caliper/caliper-body.json

fitness/scripts/caliper-pull.sh → fitness/athlete/caliper-body.json + fitness/athlete/food/ (git snapshot)
```

Apple encrypts HealthKit while the phone is locked: body exports and Health writes wait for the
next unlock. iOS does not wake an app when an iCloud file changes, so an entry logged on the Mac
reaches Apple Health within seconds while Caliper is open, otherwise at the next background
refresh (iOS picks the time, usually a few times a day) or weigh-in.

Health writes are reconciled, not appended: each sample carries the sync identifier
`caliper.food.<day>.<entry id>.<nutrient>`. Changed values replace the old sample, deleted entries
remove theirs, and days with files still downloading are skipped rather than read as deletions.

## Phase 1

The first web build replaces one complete training day, not the whole target product:

1. Brief today's readiness and plan.
2. Discuss it with narrow WHOOP, HealthKit, history, and Memory tools.
3. Confirm today's plan or an Assistant-proposed adjustment.
4. Check material changes and start the expected recorders (WHOOP / Apple Watch).
5. Log a strength-first workout in Train.
6. Review, finalize, and keep the product-owned Performance record.
7. Match the WHOOP aggregate and follow the WHOOP-to-Strava route.
8. Approve Memory-document patches that should persist.

Acceptance is two normal training weeks without external AI chat, operational Markdown, provider
CLIs, manual ID matching, or Caliper file transfer.

Read [docs/README.md](./docs/README.md) for the document map, then [Phase 1](./docs/phase-1.md).

## Data formats

`caliper-body.json` (last 30 days, `schema_version` 1): **Body Mass**, **Body Fat Percentage**,
**Lean Body Mass**. Mass in kg. Body fat is HealthKit's 0–1 ratio.

```json
{
  "schema_version": 1,
  "exported_at": "2026-08-29T16:52:57Z",
  "source": "caliper",
  "samples": {
    "body_mass": [{"start": "...", "kg": 78.1, "source": "Xiaomi Home"}],
    "body_fat_percentage": [{"start": "...", "ratio": 0.199, "source": "Xiaomi Home"}],
    "lean_body_mass": [{"start": "...", "kg": 62.6, "source": "Xiaomi Home"}]
  }
}
```

`food/library.json`: foods with values per 100 g and their source, saved meals (food + grams),
habits with a schedule (`daily`, `weekdays`, `as-needed`).

```json
{
  "schema_version": 1,
  "foods": {"clear-whey": {"name": "Vilgain Clear Whey Isolate", "per_100g": {"kcal": 352, "protein_g": 85, "carbs_g": 2.9, "fat_g": 0.2}, "serving_g": 25, "source": "label"}},
  "meals": {"usual-bowl": {"name": "Usual bowl", "items": [{"food": "rice-cooked", "g": 200}]}},
  "habits": {"whey": {"name": "Whey shake 25 g", "items": [{"food": "clear-whey", "g": 25}], "schedule": "as-needed"}}
}
```

`food/log/2026-12-10/1436-lunch.json`: one entry. Totals are computed from `items` (grams × per
100 g) plus `adhoc` rows, times `scale`; they are never stored. Basis is `weighed`, `label`,
`estimated` or `photo`; source is `mac` or `caliper`.

```json
{"id": "1436-lunch", "date": "2026-12-10", "time": "14:36", "label": "Lunch", "basis": "estimated",
 "meal": "usual-bowl", "items": [{"food": "rice-cooked", "g": 200}], "scale": 1.5, "source": "caliper"}
```

The old `caliper-intake.json` (Cal AI food read back from Health) is retired.

## Install (own iPhone)

Signed with the paid personal team `72T6DX5YZU` (FILIP DITRICH): HealthKit, background delivery,
and the iCloud Documents container `iCloud.me.ditrich.caliper`.

```bash
open Caliper.xcodeproj
```

Signing & Capabilities → Team = FILIP DITRICH. Destination = the iPhone. Run. First launch: allow
Health read for weight, body fat and lean mass, and Health write for energy, protein, carbs and fat.
Both tabs show iCloud Drive and Health status; it needs iCloud Drive on for Caliper (Settings →
Apple ID → iCloud → iCloud Drive) and Background App Refresh on.

A development build lasts as long as its profile (a year on the paid team). For no-Mac installs,
archive and ship through TestFlight.

## Simulator

This Mac’s Xcode SDK is iOS 26.5; only the 26.2 simulator runtime is installed, so `actool` cannot
compile the app icon for the simulator. The icon lives in `Caliper/Assets.xcassets`. Simulator
Health has no Xiaomi samples.

```bash
xcodebuild -project Caliper.xcodeproj -target Caliper -sdk iphonesimulator \
  -configuration Debug ONLY_ACTIVE_ARCH=YES ARCHS=arm64 \
  CODE_SIGN_IDENTITY="-" \
  SYMROOT=build/Build/Products OBJROOT=build/Build/Intermediates.noindex
xcrun simctl boot "iPhone 17 Pro"
xcrun simctl install booted build/Build/Products/Debug-iphonesimulator/Caliper.app
xcrun simctl launch booted me.ditrich.caliper
```
