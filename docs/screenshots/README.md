# App screenshots

The gallery in the README is filled from this folder. Every PNG is captured from
the running app on an iPhone 17 simulator, not drawn or mocked up.

## Capturing

Run **Actions → Screenshots → Run workflow** and turn on `commit_screenshots` to
capture the gallery and commit it here. The workflow runs
[`ScreenshotCaptureUITests`](../Grow%20CompanionUITests/ScreenshotCaptureUITests.swift)
with `CAPTURE_SCREENSHOTS=1`, exports the test attachments with
`xcrun xcresulttool export attachments`, and uploads them as the `screenshots`
artifact either way.

The same thing locally:

```sh
CAPTURE_SCREENSHOTS=1 xcodebuild test \
  -project "Grow Companion.xcodeproj" \
  -scheme "Grow Companion" \
  -destination "platform=iOS Simulator,name=iPhone 17" \
  -parallel-testing-enabled NO \
  -only-testing:"Grow CompanionUITests/ScreenshotCaptureUITests" \
  -resultBundlePath "$HOME/Screenshots.xcresult" \
  CODE_SIGNING_ALLOWED=NO

xcrun xcresulttool export attachments \
  --path "$HOME/Screenshots.xcresult" \
  --output-path "$HOME/shots"

python3 scripts/export-screenshots.py "$HOME/shots" docs/screenshots
```

Use a freshly erased simulator (Device ▸ Erase All Content and Settings): the
onboarding screens only exist before the app has a grow, and the seed never
writes over a grow that already exists.

## The demo grow

`Grow Companion/Services/ScreenshotSeed.swift` (debug builds only) inserts a
small grow when the app is launched with `-seedScreenshotGrow`: a California
profile, a flowering tent and a veg closet, three cultivars, four plants at
different stages, three weeks of readings, feeds, calibrations, four care
reminders, four journal entries, two pieces of equipment and one cycle goal. It
runs only in a debug build and only when the store has no profile, so it cannot
touch a grower's records.

Journal photos are not seeded, so journal and timeline screens show text entries
without images.

## Files

| File | Screen |
| --- | --- |
| `01-onboarding-language.png` | First run: interface language |
| `02-onboarding-age.png` | Age attestation and scope |
| `03-onboarding-jurisdiction.png` | State chosen by hand, no location |
| `04-onboarding-rule-preview.png` | The chosen state's limit and summary |
| `05-onboarding-home.png` | Residence type |
| `06-onboarding-experience.png` | Experience level |
| `07-onboarding-rules.png` | Rule summary with the confirm action |
| `08-onboarding-first-plant.png` | Optional first plant |
| `09-home.png` | Home: compliance card, today, plants, rooms |
| `10-quick-log.png` | Quick Log sheet |
| `11-garden-timeline.png` | Garden timeline |
| `12-grow-calendar.png` | Grow calendar |
| `13-room-detail.png` | Room dashboard |
| `14-plant-detail.png` | Plant detail |
| `15-journal.png` | Journal |
| `16-strains.png` | Strain library |
| `17-strain-detail.png` | Strain detail: claim against your own cycles |
| `18-rules.png` | Rules and compliance |
| `19-settings.png` | Settings |
| `20-education-library.png` | Education library |
| `21-notification-settings.png` | Notification priorities and quiet hours |
| `22-app-lock.png` | App lock |
| `23-room-sensors.png` | Room sensors |
| `24-backup.png` | Backup and restore |
| `25-export-and-delete.png` | Export and delete |
| `26-sharing.png` | Encrypted share files |
| `27-privacy.png` | Privacy boundary |
| `28-harvest-calendar.png` | Harvest calendar |
| `29-weekly-recap.png` | Weekly recap |
| `30-grow-calculators.png` | Grow calculators |
