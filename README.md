# Splash!

Landscape physics arcade for Android. Aim a pressurized stream into themed targets — toilets, bushes, campfires, hoops, craters — through wind, portals, ice, mirrors, and bosses. Built with Flutter (`splash_arcade`), package id `com.drrank1.splash`.

## Modes

| Mode | What it is |
|------|------------|
| Stages | Handcrafted chapters and star-rated clear goals |
| Endless | Procedural escalating rounds |
| Daily | Calendar-seeded challenge |
| Arcade | Survival, Stealth, Blitz, Boss, Burst, Gauntlet |
| 2P | Local party and split-screen duel |
| Level Studio | Author, verify, and share `SPLASH2` stage codes |
| Challenge-a-Friend | Invite codes (`SPLASHC1`) |
| Physics Lab | Sandbox with shareable `SPLASH1` course codes |
| Supply Shop | Coins, boosts, cosmetics, scratch ticket |

Core loop: aim angle and force, hold FLOW, read the environment, hit gold (bullseye fills faster), manage Focus / Tank / Mess, clear the quota.

## Stack

- Flutter (Material 3), landscape-first with optional portrait
- Custom 2D ballistic physics (`PhysicsEngine`)
- Local persistence (SharedPreferences + migrations)
- Localization: English and Swahili (`flutter gen-l10n`)
- Ads: pluggable `AdProvider` (Unity / AdMob / no-op) + `AdPolicy`
- IAP: Remove Ads and packs via in-app purchase layer + offline-safe economy config
- Live services (optional): Firebase cloud save, Play Games leaderboards, analytics — game stays fully playable offline with no-op backends

## Project layout

```
lib/
  main.dart
  app.dart                 # routing, theme, DI hooks
  engine/                  # physics, droplets, collisions
  models/                  # stages, progress, economy
  screens/                 # home, game, shop, studio, lab, settings
  widgets/                 # HUD, controls, shared UI
  services/                # ads, IAP, persistence, audio
  live/                    # cloud save, leaderboards, analytics adapters
  l10n/                    # ARB + generated localizations
docs/                      # overview through release (01–08), CHANGELOG, checklists
play_store/                # listing copy, icon, screenshots, privacy, AAB notes
test/                      # unit, widget, golden
.github/workflows/ci.yml   # analyze, test, Android release assemble
```

## Docs

| Doc | Topic |
|-----|--------|
| [docs/01-overview.md](docs/01-overview.md) | Fantasy, loop, package identity |
| [docs/02-architecture.md](docs/02-architecture.md) | Layers and data flow |
| [docs/03-gameplay.md](docs/03-gameplay.md) | Controls, meters, scoring |
| [docs/04-economy-ads-iap.md](docs/04-economy-ads-iap.md) | Coins, ads policy, IAP |
| [docs/05-live-services.md](docs/05-live-services.md) | Firebase / PGS / offline no-ops |
| [docs/06-level-studio.md](docs/06-level-studio.md) | Studio and share codes |
| [docs/07-testing-ci.md](docs/07-testing-ci.md) | Tests and CI |
| [docs/08-release.md](docs/08-release.md) | Build, R8, store upload |
| [docs/CHANGELOG.md](docs/CHANGELOG.md) | Release notes |
| [docs/play-store-checklist.md](docs/play-store-checklist.md) | Submission checklist |
| [play_store/store_listing.txt](play_store/store_listing.txt) | Play Store copy |

## Requirements

- Flutter stable (3.24+ recommended)
- Android SDK with `targetSdk` 35+ for release builds
- Optional: Unity / AdMob app ids and IAP product ids for production monetization

## Setup

```bash
flutter pub get
flutter gen-l10n
flutter run
```

Debug install on a connected device:

```bash
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell am start -n com.drrank1.splash/.MainActivity
```

## Tests and CI

```bash
flutter analyze
flutter test
```

GitHub Actions (`.github/workflows/ci.yml`) runs analyze, unit/widget tests, and an Android release assemble path. Prefer goldens and responsive/a11y coverage when changing UI.

## Release

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`. Release builds use R8, desugaring, and Play Core keep rules under `android/`. See `docs/08-release.md` and `docs/play-store-checklist.md`.

Do not commit production ad unit ids or signing secrets. Use local `--dart-define` / CI secrets for Unity Game ID, AdMob app id, and IAP SKUs.

## Privacy and store

- Privacy policy: [play_store/privacy_policy.md](play_store/privacy_policy.md)
- Store listing kit: [play_store/store_listing.txt](play_store/store_listing.txt)

## License

Proprietary unless otherwise noted in-repo. All rights reserved.
