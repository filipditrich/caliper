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

The iOS app reads scale samples from Apple Health and writes one JSON file you can get onto a Mac.
Xiaomi Home writes weight, body fat, and lean mass into Health; Caliper samples those types and
telemeters a 30-day dump home. The Mac coach in [`../fitness`](../fitness) is what reads it.

```text
Xiaomi scale
    │
    ▼
Xiaomi Home → Apple Health
                   │
                   ▼
         Caliper observer (iPhone)
                   │
                   ▼
         Documents/caliper-body.json
                   │
                   ▼  Share / Finder  (iCloud after $99 seat)
              fitness/athlete/
```

Apple encrypts HealthKit while the phone is locked. The app can wake on a new sample; the
read/export waits for the next unlock.

Phase 1 extends this app into an automatic HealthKit sync bridge, including Workout records. It
does not become the full on-phone assistant.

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

Last 30 days of **Body Mass**, **Body Fat Percentage**, and **Lean Body Mass**. Nothing else — no
workouts, HR, or steps.

`schema_version` 1. Mass in kg. Body fat is HealthKit’s 0–1 ratio (multiply by 100 for percent).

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

## Install (own iPhone)

No App Store. Personal Apple ID only — not an employer team.

```bash
open Caliper.xcodeproj
```

Signing & Capabilities → Team = your personal team. Destination = the iPhone. Run. First launch:
grant Health read for the three types. **Sync now**, then **Share JSON** or copy the file from
Finder → the phone → Caliper → Documents.

The free provisioning profile dies every 7 days. Rebuild when the icon greys out. Background
delivery dies with it. Automatic iCloud Drive write waits on the $99 Developer seat.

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
