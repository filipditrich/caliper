<h1 align="center">Caliper</h1>

<h4 align="center">Apple Health body-composition samples, telemetred off the phone</h4>

<p align="center">
  <img src="https://img.shields.io/badge/status-Slice%200%20Capture-0ea5e9?style=for-the-badge" alt="Slice 0 Capture" />
  <img src="https://img.shields.io/badge/source-Apple%20Health-111111?style=for-the-badge" alt="Apple Health" />
  <img src="https://img.shields.io/badge/metrics-weight%20·%20fat%20·%20lean-16a34a?style=for-the-badge" alt="weight fat lean" />
  <img src="https://img.shields.io/badge/stack-SwiftUI%20%7C%20HealthKit-334155?style=for-the-badge" alt="SwiftUI HealthKit" />
</p>

Caliper reads scale samples from Apple Health and writes one JSON file you can get onto a Mac.

A _caliper_ is the instrument that measures composition. That is the product: Xiaomi (via Xiaomi
Home) writes weight, body fat, and lean mass into Health; Caliper samples those types and
telemeters a 30-day dump home. The Mac coach in [`../fitness`](../fitness) is what reads it.

Slice 0 of a parked [personal health and fitness assistant](../ditrich.me/ideas/personal-health-fitness-assistant.md).
Dashboard, workout player, and on-phone coaching stay parked.

## Architecture at a glance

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

## What it exports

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
