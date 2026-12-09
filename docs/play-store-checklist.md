# Play Store listing checklist

Package: `com.drrank1.splash` · App name: **Splash!**

## Release build command

From the repo root (symbols + obfuscation for crash deobfuscation):

```bash
flutter build appbundle --release \
  --obfuscate \
  --split-debug-info=build/debug-info
```

Upload `build/app/outputs/bundle/release/app-release.aab` to Play Console.
Archive `build/debug-info/` with the release version for Crashlytics / symbolication.

R8 / resource shrinking is enabled in `android/app/build.gradle.kts` with
`android/app/proguard-rules.pro` (ads, Firebase, billing, Play Games, Play Core dontwarn).

Target SDK: **35+**; `compileSdk` follows Flutter (currently 36) with core library desugaring.
`flutter_local_notifications` is pinned to **22.x** so AGP 9.1 does not require compileSdk 37.

### Size snapshot (this machine, 2026-12-09 Africa/Nairobi)

| Artifact | Size |
| --- | --- |
| Debug APK (`flutter build apk --debug`) | **203.5 MB** |
| Release AAB (R8 + obfuscate + icon tree-shake) | **78.2 MB** |

R8 + resource shrink + icon tree-shake is the “after” release path. Debug APK is the unoptimized baseline for local QA (not a store upload). Icon tree-shake alone cut MaterialIcons from ~1.6 MB to ~24 KB. Re-measure after dependency changes.

## Required listing assets

| Asset | Spec |
| --- | --- |
| App icon | 512×512 PNG (32-bit) |
| Feature graphic | 1024×500 |
| Phone screenshots | ≥2, landscape preferred (e.g. 1920×1080) |
| 7" / 10" tablet screenshots | optional but recommended |
| Short description | ≤80 chars |
| Full description | ≤4000 chars |
| Privacy policy URL | Required (Data Safety) |

## Content rating

Use IARC questionnaire in Play Console. Suggested answers for Splash!:

- Violence: none / cartoon physics only
- Sexual content: none
- Language: none
- Controlled substances: none
- Gambling / simulated gambling: **no real-money gambling**; soft-currency shop + optional rewarded ads only
- User interaction: may include optional cloud save / leaderboards / share codes

Expect a rating suitable for a broad audience (typically **Everyone** / **PEGI 3** class — confirm after questionnaire).

## Data Safety form (answers)

Declare only what the shipping binary does. With live services **configured**:

| Data type | Collected? | Shared? | Purpose | Required / Optional |
| --- | --- | --- | --- | --- |
| App activity (gameplay analytics events) | Yes if Analytics on + user consent | No (to Google Analytics as processor) | Analytics | Optional (consent) |
| Crash logs | Yes if Crashlytics on | No | App functionality / stability | Optional |
| Device / diagnostics IDs | Yes (Firebase / Ads SDKs) | Ads/attribution partners per AdMob/Unity policies | Analytics, Advertising | Optional |
| Purchase history | Yes (Play Billing) | Google Play | App functionality | Optional |
| User IDs (Firebase Auth UID) | Yes if signed in | No | App functionality (cloud save) | Optional |
| Approximate location | No (unless ad SDK collects — review AdMob) | — | — | — |

With live services **not** configured (no `google-services.json`): still declare ads / IAP if those SDKs are in the binary.

Encryption in transit: **Yes** (HTTPS).
Users can request deletion: document support email + cloud-save delete path (sign out + support wipe of `users/{uid}`).

## Store listing copy tips

- Lead with the fantasy: aim the stream, fill the target, unlock bathrooms.
- Mention offline play; cloud backup / leaderboards as optional.
- Do not promise real-money rewards.

## Pre-submit smoke

1. Install release AAB via internal testing track.
2. Cold start offline → Home → PLAY → clear stage 1.
3. Shop opens; restore purchases no-ops safely without store account.
4. Settings → Data & Privacy → export / analytics toggle.
5. If Firebase configured: sign-in backup card works; Firestore `users/{uid}` updates after pause.
