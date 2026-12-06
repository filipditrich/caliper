<h1 align="center">Caliper</h1>

<h4 align="center">Personal health and fitness assistant — plus the iPhone HealthKit bridge</h4>

<p align="center">
  <img src="https://img.shields.io/badge/docs-ready-16a34a?style=for-the-badge" alt="Docs ready" />
  <img src="https://img.shields.io/badge/code-Slice%200%20Capture-0ea5e9?style=for-the-badge" alt="Slice 0 Capture" />
  <img src="https://img.shields.io/badge/source-WHOOP%20·%20Apple%20Health-111111?style=for-the-badge" alt="WHOOP and Apple Health" />
  <img src="https://img.shields.io/badge/stack-Next.js%20%7C%20SwiftUI%20%7C%20HealthKit-334155?style=for-the-badge" alt="Next.js SwiftUI HealthKit" />
</p>

This repository is the product home. Discovery is closed. The web assistant is specified and not
yet implemented. The shipping code today is the iPhone app that reads Apple Health body-composition
samples.

A _caliper_ is the instrument that measures composition. The product keeps that job and expands it:
WHOOP and Apple Health stay sources, the product owns the plan and performed results, and Strava
stays a non-AI publication route.

**Status:** Docs ready. Discovery closed and confirmed on 2026-08-31.  
**Implementation:** Not started. Start from the [delivery plan](./docs/delivery-plan.md).

## What is shipping now

The iOS app reads Apple Health and writes two JSON files into its iCloud Drive folder, which syncs
to the Mac. Xiaomi Home writes weight, body fat, and lean mass; Cal AI writes logged food. Caliper
observes those types in the background and re-exports on every new sample. The Mac coach in
[`../fitness`](../fitness) pulls them with `scripts/caliper-pull.sh`.

```text
Xiaomi scale ─► Xiaomi Home ─┐
                             ├─► Apple Health ─► Caliper observers (iPhone, background)
Cal AI (food photos) ────────┘                         │
                                                       ▼
                         Documents/caliper-body.json, caliper-intake.json
                                                       │  mirrored
                                                       ▼
                  iCloud Drive/Caliper  (~/Library/Mobile Documents/iCloud~me~ditrich~caliper/Documents)
                                                       │
                                                       ▼
                                   fitness/scripts/caliper-pull.sh → fitness/athlete/
```

Apple encrypts HealthKit while the phone is locked. The app can wake on a new sample; the
read/export waits for the next unlock.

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

## What it exports today

Last 30 days. `schema_version` 1 for both files.

`caliper-body.json`: **Body Mass**, **Body Fat Percentage**, **Lean Body Mass**. Mass in kg. Body
fat is HealthKit's 0–1 ratio.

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

`caliper-intake.json`: **Dietary Energy**, **Protein**, **Carbohydrates**, **Total Fat**. `days` are
Europe/Prague totals from HealthKit statistics (de-duplicated by Health source priority); a day
with nothing logged is absent. `entries` are the raw samples, for context only.

```json
{
  "schema_version": 1,
  "exported_at": "2026-12-05T18:02:11Z",
  "source": "caliper",
  "time_zone": "Europe/Prague",
  "days": [{"date": "2026-12-05", "energy_kcal": 1840, "protein_g": 132, "carbs_g": 190, "fat_g": 61}],
  "entries": [{"start": "...", "nutrient": "protein", "value": 42, "unit": "g", "food": "Chicken rice bowl", "source": "Cal AI"}]
}
```

## Install (own iPhone)

Signed with the paid personal team `72T6DX5YZU` (FILIP DITRICH): HealthKit, background delivery,
and the iCloud Documents container `iCloud.me.ditrich.caliper`.

```bash
open Caliper.xcodeproj
```

Signing & Capabilities → Team = FILIP DITRICH. Destination = the iPhone. Run. First launch: grant
Health read for all seven types. The status line shows iCloud Drive sync; it needs iCloud Drive on
for Caliper (Settings → Apple ID → iCloud → iCloud Drive).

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
