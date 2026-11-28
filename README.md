# Felt That

**Felt That** is an iOS 17+ SwiftUI app that monitors [USGS earthquake GeoJSON feeds](https://earthquake.usgs.gov/earthquakes/feed/v1.0/geojson.php) and filters events by distance and magnitude around your home, work, and other zones.

> **Disclaimer:** Felt That is for informational awareness only. It is **not** an emergency alerting system. Trust the [USGS](https://earthquake.usgs.gov/) and local authorities for official guidance.

## Repository layout

| Path | Purpose |
|------|---------|
| `ios/` | Xcode app (`com.feltthat.app`), StoreKit config, BG fetch |
| `FeltThatCore/` | Swift package: USGS client, Haversine filter, models, tests |
| `ios/FeltThat/Models/Place.swift` | SwiftData watch zones (migrated from UserDefaults) |
| `StoredPreferences`, `FeltEntry` | Settings + local felt journal (SwiftData) |
| `README.md` | This file |
| `.gitignore` | Xcode / SPM ignores |

## USGS data

Client-side filtering uses summary feeds (no API key):

| Period | URL |
|--------|-----|
| Past hour | `https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/all_hour.geojson` |
| Past 24 hours | `https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/all_day.geojson` |
| Past 7 days | `https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/all_week.geojson` |

The app fetches one feed (Settings → USGS feed), dedupes by USGS event id, applies magnitude threshold and Haversine radius per zone, and caches with a **60s minimum** between requests (`USGSEarthquakeClient`).

## Features (v1)

- **Onboarding:** location permission, radius (mi/km), min magnitude
- **Feed / map:** quakes in configured zones
- **Event detail:** time, depth, magnitude, link to USGS event page
- **Zones:** 1 free / 5 Pro; edit name, radius, **US ZIP lookup** or GPS / coordinates
- **Settings:** feed period, magnitude, disclaimer, local felt journal
- **Notifications (v1):** local alerts when **new** events appear (Pro + permission); background via `BGAppRefreshTask` (`com.feltthat.app.earthquake-refresh`)
- **“Did you feel it?”** journal stored locally in SwiftData (no server / no PII)

## Monetization (StoreKit 2)

Configured in `ios/FeltThat/FeltThat.storekit`:

| Tier | Product IDs | Limits |
|------|-------------|--------|
| Free | — | 1 zone, magnitude ≥ 2.5, pull-to-refresh |
| Pro | `feltthat.pro.monthly`, `feltthat.pro.yearly` | 5 zones, mag down to 1.0, local alerts, CSV export |

In Xcode: **Edit Scheme → Run → Options → StoreKit Configuration → `FeltThat.storekit`**.

## Open & build

1. Open `ios/FeltThat.xcodeproj` in Xcode 15+.
2. Select the **FeltThat** scheme and an iOS 17+ simulator or device.
3. Set your **Development Team** on the FeltThat target (signing).
4. Run.

Command line:

```bash
xcodebuild -project ios/FeltThat.xcodeproj -scheme FeltThat \
  -destination 'platform=iOS Simulator,name=iPhone 16' build
```

### Regenerate Xcode project (after adding Swift files)

```bash
python3 ios/generate_xcodeproj.py
```

Optional: `ios/project.yml` is provided for [XcodeGen](https://github.com/yonaskolb/XcodeGen) if you use it locally.

### Build failed?

| Symptom | Fix |
|---------|-----|
| `could not find module 'FeltThatCore' … found: x86_64` / `arm64` | Stale DerivedData. In Xcode: **Product → Clean Build Folder** (⇧⌘K), quit Xcode, delete `~/Library/Developer/Xcode/DerivedData/FeltThat-*`, reopen and build. |
| Signing / Development Team | Target **FeltThat → Signing & Capabilities → Team** (your Apple ID team is fine for Simulator). |
| After adding new Swift files | `python3 ios/generate_xcodeproj.py`, then clean build. |

The Xcode project disables parallel target builds so the local `FeltThatCore` package compiles before the app links.

## Tests (distance filter)

```bash
swift test --package-path FeltThatCore
```

Covers Haversine distance, radius checks, magnitude filter, and deduplication.

## v1.1 (not included)

Broadcast **push** notifications would require a small backend to watch USGS feeds and send APNs. v1 intentionally uses **foreground refresh**, **pull-to-refresh**, and **BGAppRefreshTask** with local notifications only.

## Privacy

- Policy (draft for App Store): [docs/privacy-policy.md](docs/privacy-policy.md) — replace with a dedicated URL in `LegalURLs.swift` when ready.
- Location: when-in-use for zone setup and “use current location”
- Network: USGS HTTPS feeds only
- Journal, zones, and preferences: on-device SwiftData (known event IDs remain in UserDefaults for v1)