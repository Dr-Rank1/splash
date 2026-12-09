# Changelog

All notable Splash! changes for store / QA tracking. Versions match `pubspec.yaml`.

## 1.1.0+2

### Live services (optional)
- Firebase Auth anonymous + Google link, Firestore cloud save with conflict merge
- Play Games leaderboards / achievements (placeholder IDs)
- Consent-gated Telemetry, Remote Config economy overrides, Crashlytics hooks
- App remains fully playable with zero Firebase / Play Games configuration

### Economy & ads
- AdProvider (Unity / AdMob), AdPolicy (player-first interstitial gates)
- IAP: Remove Ads, Starter Pack, coin packs (`in_app_purchase`)
- Centralized `EconomyConfig` (Remote Config overridable tunables)

### Content & modes
- Ghost racing, Time Attack, Challenge-a-Friend (`SPLASHC1`)
- Level Studio (`SPLASH2`) with verify / share
- Gauntlet perks, meta XP / missions / login calendar

### Quality
- Design system tokens (`lib/ui`), en + sw localization
- CI: analyze, test, debug APK
- Release: R8 minify + keep rules for ads / Firebase / billing

## 1.0.x

- Initial campaign (chapters / stages), arcade modes, shop, cosmetics, physics engine
