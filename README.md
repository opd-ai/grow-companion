# Grow Companion

**A private cultivation journal for a personal home grow.** Rooms, plants, care and environment logs, a journal with protected photos, harvest, drying and curing, a bundled state-rules reference, a grow calendar, per-cycle goals, a Home Screen widget and a printable grow report — all on the device, with no account, no server, no analytics and no network request of the app's own.

Grow Companion is a native iOS/iPadOS app written in SwiftUI with SwiftData. Everything it holds lives in a local store under complete file protection. A record leaves the device only when the grower writes an export or backup file or sends a single encrypted share file themselves. The privacy boundary is not a roadmap item: [`PrivacyBoundaryTests`](Grow%20CompanionTests/PrivacyBoundaryTests.swift) scans the app sources and `Info.plist` and fails the suite if a network, CloudKit or Core Location API appears.

## Contents

- [Features](#features)
- [Screenshots](#screenshots)
- [Requirements](#requirements)
- [Build and run](#build-and-run)
- [Test](#test)
- [Configuration](#configuration)
- [Continuous integration and TestFlight](#continuous-integration-and-testflight)
- [Data, privacy and security](#data-privacy-and-security)
- [Localization](#localization)
- [Project structure](#project-structure)
- [Documentation](#documentation)
- [Status, limitations and known gaps](#status-limitations-and-known-gaps)
- [Contributing](#contributing)
- [License](#license)
- [Contact](#contact)

## Features

**Onboarding and jurisdiction.** Age self-attestation (a stored flag and timestamp, never an identity check), a state chosen by hand from a bundled list, residence type, landlord consent when renting, and experience level. If the chosen jurisdiction does not permit personal home cultivation, the app opens in an education-only mode instead of tracking plants. English is the default interface language and Español (Mexico) is selectable in onboarding and later in Settings.

**Compliance reference and counting.** A bundled rule pack (`2025.05.1`, verified 2025-05-15) covering 51 US jurisdictions — 50 states and DC. Each rule carries a plain-language summary, a citation, a primary-source link, its own verified date, a counting note, plant and possession limits and, where the jurisdiction publishes one, a canopy limit. The Home screen shows a compliance ring built from the current plants and rooms, with a per-metric breakdown, a counting explanation, a configurable warning threshold, and a "Needs re-verification" flag once a rule is more than 90 days old. The Home card, the PDF report and the rule screen all state that the figure is the app's own calculation, not legal advice.

**Compliance history.** Every change to the displayed calculation appends an immutable `ComplianceSnapshot` (no duplicate writes; a SHA-256 fingerprint suppresses unchanged gardens). When a saved snapshot was made under an older pack version, a rule-change review compares the stored inputs under the new rule and records an acknowledgment. A worse status can raise one time-sensitive local notification.

**Rooms and plants.** Rooms with type, canopy area, light fixture and wattage; plants with stage, stage events, mother/clone lineage, origin and notes. Per-room extras include light schedules with a flowering-plant warning, target temperature and humidity ranges with feed drift checks, and a training-screen (SCROG) planner that maps branches to grid squares.

**Care logging.** Environment readings (temperature, humidity, PPFD), feed and runoff events, pH/EC meter calibrations, light-schedule changes, feed schedules with weeks and products, treatments with withdrawal periods, scouting checks, equipment with service intervals and history, and care reminders with local notifications across six categories (watering, feeding, readings, calibration, curing, compliance). Notifications support per-category priority, quiet hours, and generic lock-screen copy that never names a plant or room.

**Quick Log, timeline and calendar.** Quick Log records a water/feed, a reading, a journal note or a stage change in one sheet, prefilled from the last record in the room and blocked if a stage change would exceed the jurisdiction limit. A day-grouped garden timeline merges every timestamped record type, with room, plant and type filters. The grow calendar merges reminders, stage windows, harvest forecasts, equipment service dates and drying/curing checks, and lets a reminder be moved to another day with explicit rescheduling of its notification.

**Journal, photos and reports.** A cultivation journal with observation tags, protected photos and search by note, tag, plant, strain, room or kind. Photos are re-encoded on import so location metadata does not survive, and are stored under complete file protection. A photo timeline with side-by-side compare, and a PDF grow report (`Grow-Report-yyyy-MM-dd-HHmm.pdf`) with compliance, stage, feeding, environment, training, treatment, scouting and harvest sections. Journal entries are excluded from the report unless the grower includes them; photos are never embedded.

**Harvest through cure.** Harvest logging with wet/dry weight and disposition limited to retained, consumed at home or destroyed; drying sessions with checks; curing with burp schedules; yield figures including grams per watt; harvest forecasts; cycle archives; and a cultivar comparison that sets the grower's own finished cycles side by side with the sample size behind each average.

**Strains and breeders.** A library of 12 bundled cultivar templates across 11 breeders, an observed-versus-claimed flowering comparison, ratings, a breeder reference with 11 bundled profiles, and the grower's own notes and links per breeder.

**Light-distance guidance.** For each room, the app compares the fixture-to-canopy distance with the cited band for the room's stage. On LiDAR devices a centre depth sample supplies the distance; on every device a typed value is a complete path. Only the resulting distance is stored, with its method. Depth frames are never saved.

**Grow goals and recaps.** One goal record for the current cycle — dry yield, flowering time and logging completeness — measured against existing records, always shown as a value against the grower's own target. Plus a weekly recap, room comparison, performance trends, an anomaly review of environment patterns, and on-device calculators.

**Learning.** An offline education library with four topics (fundamentals, pest checks, drying and curing, compliance) and six lessons, each with a four-item checklist, a review date tied to the rule pack, an apply destination, and local reading progress that delete-all clears.

**Data controls.** A password-protected backup and restore, a verified ZIP export (JSON + one CSV per record type + optional journal photos), delete-all, and an encrypted share file for one recipient. Store recovery replaces an "empty grow" failure mode: an unreadable store routes to a recovery screen and is moved aside intact, never silently replaced with an empty in-memory store.

**Platform surface.** A WidgetKit extension showing today's care counts on the Home Screen (small) and Lock Screen (rectangular), a Siri/Shortcuts action to log a watering, and an optional app lock (Face ID, Touch ID or the device passcode) with a grace period and an app-switcher privacy cover.

**Accessibility and formatting.** The design's own type scale follows the iOS text-size setting, capped at 145%; charts carry disclosure tables of their values; VoiceOver labels are combined per row; numbers, dates and weights follow the chosen interface language.

## Screenshots

Every image below comes from the running app: [`ScreenshotCaptureUITests`](Grow%20CompanionUITests/ScreenshotCaptureUITests.swift) drives a debug build on an iPhone 17 simulator and photographs each screen, from a small demo grow seeded with `-seedScreenshotGrow`. Nothing here is a mockup.

**The PNGs are not committed yet.** Run **Actions → Screenshots → Run workflow** with `commit_screenshots` on to capture them into `docs/screenshots/`; without that, download the workflow's `screenshots` artifact and copy the files in yourself. The file list, the command-line equivalent and the demo data are in [docs/screenshots](docs/screenshots/README.md). Captured in English at the default text size.

**First run** — language first, then the age attestation, the state chosen by hand (no location permission or lookup), the rule summary with its confirm step, and the optional first plant.

<p>
  <img src="docs/screenshots/01-onboarding-language.png" width="230" alt="Onboarding: language">
  <img src="docs/screenshots/02-onboarding-age.png" width="230" alt="Onboarding: age attestation">
  <img src="docs/screenshots/03-onboarding-jurisdiction.png" width="230" alt="Onboarding: jurisdiction">
</p>
<p>
  <img src="docs/screenshots/04-onboarding-rule-preview.png" width="230" alt="Onboarding: the state's limit">
  <img src="docs/screenshots/05-onboarding-home.png" width="230" alt="Onboarding: residence">
  <img src="docs/screenshots/06-onboarding-experience.png" width="230" alt="Onboarding: experience">
</p>
<p>
  <img src="docs/screenshots/07-onboarding-rules.png" width="230" alt="Onboarding: rule summary">
  <img src="docs/screenshots/08-onboarding-first-plant.png" width="230" alt="Onboarding: first plant">
</p>

**Home and the daily tools** — the compliance card with its counting note and history, Quick Log, the garden timeline, the grow calendar, the harvest forecast, the weekly recap and the calculators.

<p>
  <img src="docs/screenshots/09-home.png" width="230" alt="Home">
  <img src="docs/screenshots/10-quick-log.png" width="230" alt="Quick Log">
  <img src="docs/screenshots/11-garden-timeline.png" width="230" alt="Garden timeline">
</p>
<p>
  <img src="docs/screenshots/12-grow-calendar.png" width="230" alt="Grow calendar">
  <img src="docs/screenshots/28-harvest-calendar.png" width="230" alt="Harvest calendar">
  <img src="docs/screenshots/29-weekly-recap.png" width="230" alt="Weekly recap">
</p>
<p>
  <img src="docs/screenshots/30-grow-calculators.png" width="230" alt="Grow calculators">
</p>

**Rooms and plants** — the room dashboard (photoperiod, canopy, light distance, training screen, care sections) and one plant's whole record with its stage history.

<p>
  <img src="docs/screenshots/13-room-detail.png" width="230" alt="Room dashboard">
  <img src="docs/screenshots/14-plant-detail.png" width="230" alt="Plant detail">
</p>

**Journal and strains** — the cultivation journal with its filters and search, the strain library, and a strain that sets the breeder's claim beside the grower's own finished cycles.

<p>
  <img src="docs/screenshots/15-journal.png" width="230" alt="Journal">
  <img src="docs/screenshots/16-strains.png" width="230" alt="Strain library">
  <img src="docs/screenshots/17-strain-detail.png" width="230" alt="Strain detail">
</p>

**Rules** — the bundled rule pack for the chosen jurisdiction, the live calculation, the saved history and the federal notice.

<p>
  <img src="docs/screenshots/18-rules.png" width="230" alt="Rules and compliance">
</p>

**Settings, data and privacy** — units, language, the widget setting, alerts, and every data control: education, notifications, app lock, sensors, backup, export and delete, sharing and the privacy boundary.

<p>
  <img src="docs/screenshots/19-settings.png" width="230" alt="Settings">
  <img src="docs/screenshots/20-education-library.png" width="230" alt="Education library">
  <img src="docs/screenshots/21-notification-settings.png" width="230" alt="Notification settings">
</p>
<p>
  <img src="docs/screenshots/22-app-lock.png" width="230" alt="App lock">
  <img src="docs/screenshots/23-room-sensors.png" width="230" alt="Room sensors">
  <img src="docs/screenshots/24-backup.png" width="230" alt="Backup and restore">
</p>
<p>
  <img src="docs/screenshots/25-export-and-delete.png" width="230" alt="Export and delete">
  <img src="docs/screenshots/26-sharing.png" width="230" alt="Sharing">
  <img src="docs/screenshots/27-privacy.png" width="230" alt="Privacy">
</p>

## Requirements

- macOS with **Xcode 26 or later** and the **iOS 26 SDK**. The deployment target is iOS 26.0 in every configuration; every GitHub Actions workflow pins Xcode **26.4.1** on a `macos-26` runner.
- An iPhone or iPad on iOS 26.0 or later, or an iOS 26 simulator runtime.
- **No third-party dependencies.** All four targets declare no package products, there is no `Package.resolved`, and no CocoaPods or Carthage setup. Only Apple frameworks are used (SwiftUI, SwiftData, WidgetKit, AppIntents, CryptoKit, LocalAuthentication, CoreBluetooth, ARKit, UserNotifications, UIKit).
- An Apple Developer team and provisioning for installing on a physical device or delivering to TestFlight. Simulator builds need no signing identity.
- Optional device hardware enables optional features: Face ID/Touch ID for the app lock, LiDAR for measured light distance (typed distance works without it), camera for measurements, Bluetooth for sensor scanning.

## Build and run

```sh
git clone https://github.com/opd-ai/grow-companion.git
cd grow-companion
open "Grow Companion.xcodeproj"
```

The project has two schemes, `Grow Companion` and `Grow CompanionWidgetExtension`:

```sh
xcodebuild -list -project "Grow Companion.xcodeproj"
```

In Xcode, select the **Grow Companion** scheme, choose a simulator or device, and Run. Build settings use automatic signing but the project declares no `DEVELOPMENT_TEAM`, so for a device build select your team under *Signing & Capabilities* first.

Command-line build, verified while writing this README on a macOS build machine:

```sh
xcodebuild build \
  -project "Grow Companion.xcodeproj" \
  -scheme "Grow Companion" \
  -destination "generic/platform=iOS" \
  CODE_SIGNING_ALLOWED=NO
```

The scheme builds the widget extension as a dependency of the app target.

## Test

Unit and service tests use [Swift Testing]; the UI tests use XCTest. This is the command CI runs (CI also passes a package-cache path), on an iPhone 17 simulator:

```sh
xcodebuild test \
  -project "Grow Companion.xcodeproj" \
  -scheme "Grow Companion" \
  -destination "platform=iOS Simulator,name=iPhone 17" \
  -parallel-testing-enabled NO \
  CODE_SIGNING_ALLOWED=NO
```

The screenshot harness, `ScreenshotCaptureUITests`, lives in the same UI test target but skips itself unless `CAPTURE_SCREENSHOTS=1`, so this run never captures the gallery.

Two suites are structural guards worth knowing about:

- `PrivacyBoundaryTests` fails if `URLSession`, `CloudKit`, `CKContainer`, `CLLocationManager`, `CLGeocoder`, `import CoreLocation` or an `NSLocation…` key appears in the app, widget or `Info.plist`.
- `DataSafetyTests` fails if a model in the schema is missing from export or delete-all, and rejects tampered, malformed or newer-than-supported backup envelopes.

**What was and was not verified here:** `xcodebuild build` and `xcodebuild build-for-testing` both succeed for `generic/platform=iOS` (app, widget, unit-test and UI-test bundles all compile). The test suite itself was **not executed** in this environment because no iOS simulator runtime is installed; CI is where it runs. See [Status, limitations and known gaps](#status-limitations-and-known-gaps).

## Configuration

The app needs no configuration to run: **no environment variables, no secrets, no config files, no `Info.plist` substitution, no backend**. What is configurable lives in the app:

- Settings → units (metric or imperial), compliance warning threshold, interface language, whether the widget may show task names, app lock and grace period, notification priorities and quiet hours, room sensors, backup/restore, export/delete, sharing, education library, equipment, reports, anomaly review, harvest planning, and the privacy screen.
- Bundled content is code: the rule pack (`Grow Companion/Rules/`), cultivar templates (`Services/StrainCatalog.swift`), breeder profiles (`Services/BreederLibrary.swift`) and education lessons (`Services/EducationLibrary.swift`). There is no remote content download, so new content arrives with an app update.
- The widget reads a small JSON snapshot from the App Group container `group.com.opdai.growcompanion.shared` (`care-snapshot.json`); the app writes it. The widget's tap URL is `growcompanion://today`.

Release identifiers configured in the project:

| Target | Bundle identifier | Entitlements |
| --- | --- | --- |
| Grow Companion | `com.opdai.growcompanion` | App Group `group.com.opdai.growcompanion.shared`, time-sensitive notifications |
| Grow CompanionWidgetExtension | `com.opdai.growcompanion.growcompanionwidgetextension` | App Group `group.com.opdai.growcompanion.shared` |

## Continuous integration and TestFlight

- **`.github/workflows/ios-ci.yml`** runs on pushes and pull requests to `main`: selects Xcode 26.4.1 on `macos-26`, caches and resolves package dependencies, then runs unit and UI tests on an iPhone 17 simulator with signing disabled. No credentials required.
- **`.github/workflows/testflight.yml`** runs on `v*` tags or manually from Actions. It validates the configured app, widget and App Group identifiers against the project build settings and both entitlement files, archives with Xcode automatic signing using a Team App Store Connect API key, exports an IPA and uploads it with `xcrun altool`.
- **`.github/workflows/screenshots.yml`** runs manually and only with your input: it runs the screenshot harness on an iPhone 17 simulator, exports the PNGs and uploads them as the `screenshots` artifact. With `commit_screenshots` on it also commits them to `docs/screenshots/`, which is what fills the gallery in this README.

Add these **repository secrets**: `APPLE_TEAM_ID`, `APP_STORE_CONNECT_API_KEY_ID`, `APP_STORE_CONNECT_ISSUER_ID`, `APP_STORE_CONNECT_API_PRIVATE_KEY`.

Add these **repository variables**: `IOS_BUNDLE_ID`, `IOS_WIDGET_BUNDLE_ID`, `IOS_APP_GROUP_ID`.

The identifiers in the project were chosen from the repository owner; whether they are registered and available for a given Apple Developer team is not something this repository can verify.

Before the workflow can succeed, both bundle IDs and the App Group must be registered for the developer team, the App Group enabled for both identifiers, and the time-sensitive-notification entitlement permitted for the app ID. The API key must be a **Team** key with signing permissions. The full checklist, including why a Team Admin key is needed, is in [docs/CI-CD.md](docs/CI-CD.md). A successful archive and upload is not an App Store submission, and a simulator build is not a release approval.

## Data, privacy and security

- **Local only.** No account, sign-in, device pairing, CloudKit, sync or remote rule download. No analytics, advertising, crash reporter or third-party SDK. No location permission and no geocoding: the grower picks a state.
- **At rest.** The SwiftData store and photo directory are prepared with complete file protection; photos are re-encoded on import with location metadata removed. The optional app lock uses `.deviceOwnerAuthentication` (biometrics with the device passcode as fallback) and fails closed when authentication cannot be evaluated. A separate window covers the app in the app switcher.
- **Backup and export.** Backups and exports are files the grower chooses to write; copies made afterwards, device backups and iCloud backups are outside the app. New backups use the `GROWBACK2` envelope — PBKDF2-HMAC-SHA256 at 210,000 iterations with a random 16-byte salt and AES-GCM, parameters recorded inside the envelope — and the legacy `GROWBACK1` envelope still restores. Restore validates structure, manifest counts, photo paths and photo encoding, and rehearses the entire restore in a throwaway store before replacing anything. Export format v2 is a ZIP (`grow-companion.json`, `csv/`, optional `photos/`, `README.txt`) with a manifest; a password-protected export uses the same v2 envelope (`GROWENC2`).
- **Sharing.** A share file (`Grow-share-<stamp>`) is sealed for one recipient's device key and signed by the sender: X25519 + HKDF-SHA256 + AES-256-GCM + Ed25519 in a versioned binary envelope. Only the chosen categories are projected into the payload; the cultivation journal, photos, county and plant notes are never included, and nothing is merged into the recipient's records. **The envelope has not been independently reviewed**, and the app has no transport — the grower hands the file over themselves. Revoking a grant records it locally and cannot recall a file already delivered.
- **Delete-all.** Removes app-owned records, photos, pending notifications, the device key and app preferences, throws instead of swallowing failures, verifies the remaining counts, and states that Files copies and device or iCloud backups are outside the app.

Deeper reading: [docs/PRIVACY_ARCHITECTURE.md](docs/PRIVACY_ARCHITECTURE.md), [docs/DATA_SAFETY.md](docs/DATA_SAFETY.md), [docs/E2EE_DESIGN.md](docs/E2EE_DESIGN.md), [docs/PRIVACY_REVIEW.md](docs/PRIVACY_REVIEW.md).

## Localization

English is what the app opens in, on every device, whatever the phone is set to. Español (Mexico) is offered in onboarding and Settings, with `es_MX` formatting for dates and numbers. The Spanish draft in [`Localizable.xcstrings`](Grow%20Companion/Resources/Localizable.xcstrings) covers the interface including variable strings and plurals; legal and rule copy stays English so exactly one reviewed version of it exists, and the app says so. `LocalizationCatalogTests` fails the build when a value is missing or changes its format specifiers, or a plural entry lacks `one`/`other`. A translator review and a device pass at the largest text size are still outstanding — see [docs/LOCALIZATION.md](docs/LOCALIZATION.md).

## Project structure

```
Grow Companion/                 App target (SwiftUI + SwiftData)
  Grow_CompanionApp.swift       Entry point: store boot, app lock, language
  ContentView.swift             Root switch: onboarding / education-only / tracked app
  Models/                       Schema V1–V7, record types, enums
  Services/                     Compliance, care, timeline, goals, calendar, export,
                                backup, sharing, encryption, notifications, photos,
                                reports, education, breeder reference, localization
  Rules/                        Bundled rule pack, jurisdiction data, legal copy
  Views/                        Home, care, journal, rooms, plants, harvest, strains,
                                compliance, education, garden, settings, sharing
  Design/                       Theme, shared components, chart tables
  Intents/                      Siri/Shortcuts "Log a watering"
  Resources/                    Localizable.xcstrings
Grow CompanionWidgetExtension/  WidgetKit care-count widget
Grow CompanionTests/            Swift Testing suites (34 files)
Grow CompanionUITests/          Launch-level UI tests and the screenshot harness
docs/                           Product, privacy, feature and release documentation
  screenshots/                  PNGs captured by the Screenshots workflow
scripts/                        export-screenshots.py, used by that workflow
```

Notable internals: the store is explicitly versioned (`CultivationSchemaV1`…`V7` with six lightweight additive migration stages, `CultivationMigrationPlan`), and `DataInventory` is the single model list that export, backup, restore, delete-all and the coverage tests all read.

## Documentation

- [Feature plan and privacy boundary](docs/FEATURE_PLAN.md) · [Roadmap and product reference](docs/ROADMAP.md)
- [Data safety and recovery](docs/DATA_SAFETY.md) · [Privacy architecture](docs/PRIVACY_ARCHITECTURE.md) · [Privacy review (historical)](docs/PRIVACY_REVIEW.md) · [Encrypted share design](docs/E2EE_DESIGN.md)
- [Compliance history](docs/COMPLIANCE_HISTORY.md) · [Localization status](docs/LOCALIZATION.md) · [CI/CD and release](docs/CI-CD.md)
- Feature notes: [garden timeline and Quick Log](docs/GARDEN_TIMELINE_AND_QUICK_LOG.md), [photo timeline and grow report](docs/PHOTO_TIMELINE_AND_GROW_REPORT.md), [calendar, goals and widget](docs/V2_3_CALENDAR_GOALS_WIDGETS.md), [light-distance guidance](docs/LIGHT_DISTANCE_GUIDANCE.md), [breeder reference](docs/BREEDER_REFERENCE.md), [education library](docs/EDUCATION_LIBRARY.md)

## Status, limitations and known gaps

Stated plainly, because the repository documents them:

- **Room sensors are partial.** Settings → Room sensors pairs a Bluetooth (CoreBluetooth scan) or Wi-Fi sensor to a room and records its identity, transport and assignment. Reading ingestion has a timestamp-validating service (`SensorConnectionService.ingest`, rejecting stale or replayed readings), but nothing in the app currently subscribes to a peripheral, so sensor readings are not ingested automatically. Manual readings are the complete path today.
- **No sync, by design.** There is no multi-device record, no community surface, no consultant access and no personal-effect journal; a grow moves between devices with a backup or export.
- **Share encryption is unreviewed** and the app has not been updated with App Store privacy labels for sharing.
- **Tests have not run in this environment** (no simulator runtime); the suite compiles and CI executes it. Migration fixtures from released builds do not exist, so the migration test builds a V1 store locally.
- **Device-level checks remain outstanding**: file protection on a locked device, Face ID/passcode lifecycle, notification privacy, widget rendering, a two-device share test, the Siri watering action, and layout at the largest text size in both languages.
- **The rule pack is dated.** It is bundled, not fetched, and the rule screen flags a rule more than 90 days old as needing re-verification. Content changes need their own review; the shipped pack was reviewed on 2026-11-07.
- **iPad support is declared** (`TARGETED_DEVICE_FAMILY = "1,2"`, with all four orientations) but no iPad-specific layout or device pass is documented.

## Contributing

There is no `CONTRIBUTING.md`; these are the conventions the repository itself enforces:

1. **Keep the privacy boundary.** A change that adds a network request, CloudKit, Core Location, analytics or a third-party SDK is out of scope for this product and will fail `PrivacyBoundaryTests`.
2. **Keep data controls complete.** A new `@Model` must be added to `DataInventory`, `ExportService.exportedModelNames`, the backup/restore path and delete-all; `DataSafetyTests` fails otherwise. New schema changes go in as a new versioned schema plus one lightweight additive stage.
3. **Add tests beside the feature.** Unit and service tests use Swift Testing (`@Test`), with pure functions where possible so views stay thin.
4. **Keep interface copy in the String Catalog**, including variable strings (use the compiled pattern from a build's `.stringsdata`, not the source interpolation) and plural variations for counts. Legal and rule copy stays English.
5. **Follow the app's own voice and legal limits**: claims labelled as claims, no product or medical advice, harvest dispositions limited to retained, consumed at home or destroyed.
6. **Let CI run the suite** on pushes and pull requests to `main`, and update the relevant file in `docs/` when behaviour changes.

## License

**No license file is included in this repository.** Absent a license, the default is that all rights are reserved; do not redistribute or reuse the code or its bundled content without the owner's permission. If a license is intended, add a `LICENSE` file and update this section.

## Contact

Repository: [github.com/opd-ai/grow-companion](https://github.com/opd-ai/grow-companion)

The app's compliance, breeder and education content is reference material, not legal advice; every rule shows the date its text was last updated and links to a primary source where one exists.

[Swift Testing]: https://developer.apple.com/documentation/testing
