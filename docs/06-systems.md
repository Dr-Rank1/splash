# 06 — Supporting Systems

Progression, cosmetics, audio, ads, sharing, and achievements.

---

## Progress & Persistence

**Class:** `ProgressRepository`  
**Storage:** SharedPreferences key `splash_progress_v3` (JSON)

### PlayerProgress fields (grouped)

**Campaign**

- `highestUnlockedLevel` (1–36)
- `starsByLevel`, `bestAccuracyByLevel`
- `totalFlushes`

**Economy**

- `coins` (start 30, clamp 0–99999)
- `supplies` map per `SupplyKind` with stock caps

**Mode records**

- Endless best score/streak
- Blitz best clear count
- Boss rush best index
- Daily completed date + streak count/date
- Daily scratch date

**Cosmetics**

- Equipped hat / stream / pet / theme
- Unlocked sets for each
- `customStreamColorValue`
- `loadouts` presets

**Meta**

- Achievements earned
- Last aim & best arc per level
- Hits by target kind (mastery)
- Active heat modifiers
- Control/accessibility flags
- `uiThemeMode` (`system` / `light` / `dark`)
- `localeCode` (`null` = follow device, else `en` / `sw`) — UI language, applied instantly
- `graphicsQuality`
- `claimedChapterChests` — set of `"$chapterIndex:$threshold"` keys (9★ / 18★ chests; see `EconomyConfig`)
- `leftHanded` — mirrors bottom HUD clusters (default false)
- `hudScale` — in-game HUD scale 0.8–1.3 (default 1.0)
- `seenGadgetTips` — dismissed first-time gadget tip ids (portal, mirror, ice, …)
- `aimScheme` — knob / slingshot / tapToAim / joystick (new installs: slingshot; migrate from legacy flags)
- `aimSnap`, `aimSensitivity` (0.5–2), `aimSmoothing` (0–1)
- `assistMode` — Relaxed play via level-config copy
- `colorMode`, `highContrastHud`, `hapticIntensity`
- `displayName` (1–16 chars, default `Player`)
- `totalPlaySeconds` — accumulated in `GameScreen` while a round is open
- `joinedAtMs` — stamped on first save
- `dailyHistory` — compact capped list of daily date keys (max 56) for the Profile heat-map
- `analyticsConsent` — gates `Telemetry` (Firebase Analytics when configured)
- `updatedAtMs` — cloud conflict clock (coins/supplies follow the later device)
- `cloudBackupDismissed` — hides the Sign-in backup card
- `dailyBestScore` — best Daily score for Play Games
- `masterVolume` / `musicVolume` / `sfxVolume` / `ambienceVolume` (0–1; wired to `SoundService` + `MusicService`)
- `onboardingVersion` — completed onboarding script version (`0` = not finished; missing key on load ⇒ treat as current for legacy saves)
- `onboardingStep` — resume index within the script (`OnboardingConfig` phase constants)
- `playerXp` — lifetime XP; level derived via `XpCurve` (`EconomyConfig.xpBase + xpPerLevel * N` per level)
- `dailyMissionsJson` / `weeklyMissionsJson` + day/week keys + reroll salt — date-seeded missions
- `loginLastClaimDayKey` / `loginCycleIndex` / `loginStreak` / `loginFreezeCharges` — 7-day login calendar
- `sideQuestMedals` — earned per-stage side-quest medal ids
- `notificationsEnabled` / `notificationHour` / `notificationMinute` — opt-in local reminders (default 18:00)

### Meta progression (`lib/meta`)

- **XP:** stars, bullseyes, combo tiers, mode clears (+ Blitz/Daily/Boss bonuses); level-up grants coins every level, a supply every 5, cosmetics at 10/20/30
- **Missions:** 3 daily + 3 weekly from `MissionGenerator`; progress via `MetaEventBus` fed by `LevelResult`; one reroll/day (coins or rewarded ad)
- **Login calendar:** 7-day escalating coins; day 7 epic bundle + freeze charge; freeze purchasable; timezone-safe `DayClock` (future stamps never break streaks)
- **Side quests:** 3 optional medals per stage from tags; coins on first earn; shown on Stage Card
- **Notifications:** `flutter_local_notifications` daily + streak-at-risk; Android 13 `POST_NOTIFICATIONS` opt-in only

### Export / import

`ProgressCodec` encodes/decodes the v3 JSON map used by SharedPreferences. Settings → Data & Privacy can share a JSON backup or import one (merge max-records / union unlocks, or full replace). Invalid files are rejected.

### Initial inventory

```
coins: 30
supplies: Extra Time ×1, Reserve Tank ×1
unlocked: stage-default hat, classic stream, no pet,
          free themes (auto, sunny, spa, pastel, moonlight)
```

### Reset

`resetStatsKeepSettings` / `ProgressCodec.resetKeepSettings` rebuilds `PlayerProgress.initial()` but preserves control/audio/theme preference flags, display name, join date, analytics consent, and volume sliders. UI confirms by typing `RESET`.

---

## Economy

### Earning coins

| Source | Typical amount |
|--------|----------------|
| Mid-air coin rings / bubbles / knocks | Configured per pickup (+ engine `collectedBonusCoins`) |
| Campaign first clear | 20 + 5×(stars−1) |
| Campaign star improve | 8 + 5×newStars |
| Endless clear | 12 + streak bonus |
| Stealth clear | 20 (+10 if quiet) |
| Burst / Boss / Duel | +22 |
| Daily first / repeat | 45 / 15 |
| Party finish | +15 |
| Heat modifiers | ×1.30 on eligible modes |
| Achievements | 15–25 each (see below) |
| Rewarded ad | +25 |
| Scratch ticket | prize.coins ± free supply |

### Spending coins

- Supply boosts (25–40 each, stock capped)
- Cosmetics (hats 35–70, streams 30–65, pets 25–60, themes 25–35)

---

## Supplies

| Kind | Cost | Max | In-round effect |
|------|------|-----|-----------------|
| Extra Time | 25 | 5 | +40% Focus |
| Extra Chance | 40 | 3 | +1 life / continue |
| Steady Aim | 30 | 5 | Cut wobble & spray ~50% |
| Reserve Tank | 25 | 5 | +30% Tank |

Purchased in shop; consumed from pouch during play (or continue UI).

---

## Cosmetics

### Hats (`CharacterHat`)

Stage Default, Propeller Cap, Duck Bandana, Wizard Cone, Brass Diver, Royal Crown.

### Stream styles (`StreamStyle`)

Classic gold, Sparkling Soda, Frost Slush, Stardust, Champagne, Pastel Prism, Custom Dye (FlexColorPicker).

### Pets (`CompanionPet`)

None, Quack Buddy duck, Pond Frog, Pier Crab, Dorm Cat (reacts to spills).

### Themes (`BathroomTheme`)

Free: Auto Chapter, Sunny Loft, Zen Spa, Pastel Arcade, Moonlight.  
Paid: Nordic Wood, Matcha Court, Citrus Sorbet, Blueprint.

`RoomThemePalette.resolve` maps theme (+ auto-by-chapter) to concrete wall/floor/porcelain/pajama colors for painters.

### Loadouts

Named preset bundling hat+stream+pet+theme for one-tap equip.

---

## Achievements (Stickers)

| ID | Title | Condition | Reward |
|----|-------|-----------|--------|
| sniper | Sniper Clean | ≥99% accuracy & 0 mess hits | 15 |
| billiard | Bank Wizard | Bank win or ≥10 banked hits | 15 |
| gentleman | Lid Gentleman | Closed-lid stage with 0 lid hits | 15 |
| combo25 | Melody Streak | Max combo ≥ 25 | 15 |
| stealth | Silent Ninja | Stealth clear with noise < 40% | 20 |
| blitz | Blitz Sprinter | ≥4 Blitz clears in one run | 20 |
| daily | Daily Regular | Beat any Daily | 20 |
| champion | Grand Champion | 36+ stars or clear final stage | 25 |

Unlocked once; toast on unlock; coins granted immediately.

### Target Mastery

Lifetime hits per `TargetKind` name:

| Hits | Rank |
|------|------|
| <50 | Rookie |
| ≥50 | Bronze |
| ≥200 | Silver |
| ≥500 | Gold |

---

## Audio & Haptics

### `SoundService` (SFX)

Built on **flutter_soloud** (C++ mixer):

1. Preloads ~30 wav assets from `assets/sfx/` (missing files skipped)
2. Continuous flow loop (`quiet_shh.wav`) pitch/volume follows pressure + combo
3. One-shots throttled per key to avoid spam; volumes = Master × SFX
4. Combo chimes `chime_0`…`chime_5` escalate with streak; soft `combo_break_tsk` on break
5. Target-specific hit sounds (bush, fire, bottle, net…)
6. Room DSP via SoLoud filters:
   - **Freeverb** in tiled/indoor scenes
   - **Biquad lowpass** underwater (aquarium/sub)
   - **Echo** on cosmic/harsh scenes (moon, alley, volcano, stadium)
7. Haptics via `vibration` package, scaled by `hapticIntensity` (light tick throttled on hits, medium bullseye, heavy win/fail)

### `MusicService` (music + ambience)

- Menu / per-chapter / boss loops + intensity layer (`assets/music/*.ogg`)
- Per-scene ambience (`assets/ambience/<LevelScene>.ogg`) at low volume, ducked while streaming
- Crossfades, stinger ducking, pause on app background
- Missing oggs skipped silently — see [audio-needs.md](audio-needs.md)

### Game feel (`lib/feel/`)

- `GameFeelController` — hit-stop (dt scale in GameScreen only), camera punch spring, shake falloff, combo glow/announcer, win flash/push-in, fail desaturate
- `CharacterMood` — calm / focused / panic / joy / oops / relief drawn in `CharacterRenderer`
- `reducedMotion` disables hit-stop, punch, and shake

`testMode` disables real audio for widget tests.

---

## Ads (`AdService` + `AdPolicy`)

Provider interface (`AdProvider`) with **Unity** (default) and **AdMob** backends. Select via `--dart-define=AD_PROVIDER=unity|admob` (Remote Config later). Unit/app IDs live in gitignored `lib/config/ad_ids.dart` (copy from `ad_ids.example.dart`); debug uses platform test IDs. Never commit real IDs.

**AdPolicy** (pure Dart):

- Interstitials only after a **WIN** result; never mid-play or after fail
- Never in first session or stages 1–5; need ≥3 clears and ≥120 s since last ad; daily cap
- Skipped entirely for Remove Ads buyers
- Rewarded stays optional for payers (2× coins, revive, hint, scratch, free coins)
- Free Coins: 5/day, 3-minute cooldown
- Preload after each show; graceful “No ad available…”; all ads off in `testMode`

## IAP (`IapService`)

`in_app_purchase` with product IDs in `lib/config/iap_products.dart` (placeholders). Products: Remove Ads, Starter Pack (48 h offer after stage 6), 3 coin packs. Prices from the store; restore on Settings and Shop; entitlements in `PlayerProgress` (`removeAds`, `starterPackPurchased`, …). Fake store for unit tests; no-ops safely in `testMode`.

## Economy (`lib/data/economy_config.dart`)

Single source for coin rewards, prices, caps, ad frequency, and IAP grants. Chapter-chest helpers in `lib/config/economy_config.dart` re-export those values. Ad frequency / hint / rewarded-coin tunables read `RemoteOverrides` (Firebase Remote Config when configured; else compiled defaults).

## Live services (`lib/live/`)

Optional Auth, Cloud Save, Play Games leaderboards, Telemetry, Remote Config, Crashlytics. All behind interfaces with no-op defaults — see **`docs/live-services-setup.md`**. App is fully playable with zero Firebase/Play config.

## CI & release

- GitHub Actions: `.github/workflows/ci.yml` — `pub get`, `analyze`, `test`, `build apk --debug`
- Release AAB / R8 / Data Safety: **`docs/play-store-checklist.md`**
- Changelog: **`docs/CHANGELOG.md`**

---

## Shaders (`ShaderService`)

Asynchronously loads:

- `shaders/liquid_stream.frag` — metaball ribbon along droplet segments
- `shaders/water_ripple.frag` — impact caustics

Exposed as `FragmentProgram` / shader instances to `BathroomPainter`. Failure → Canvas fallback drawing.

---

## Sharing

### Result share (`ShareService`)

Uses `share_plus` to share text summaries of wins.

### Physics Lab codec (`LevelShareCodec`) — `SPLASH1:`

Prefix `SPLASH1:` + URL-safe Base64 JSON:

```
{ w, d, t, s, dr, g, b?:[[x,y,r]…], m?:[[x1,y1,x2,y2]…] }
```

Still decodes unchanged. Level Studio imports `SPLASH1:` into a `StudioLevel` (bumpers/mirrors only) with a warning.

### Level Studio codec (`StudioCodec`) — `SPLASH2:`

Prefix `SPLASH2:` + URL-safe Base64 JSON (`v: 2`):

```
{ v, id, name, emoji, scene, target, toiletX, bowlRimY, bowlHalfWidth,
  phys:{d,t,s,dr,g}, objs:[{k,x,y,…}], verified, tape?, author, updatedAtMs }
```

Clamps geometry/physics, enforces object cap, rejects oversized payloads and unknown schema versions with a friendly message. Unknown gadget `k` values are skipped with a clear warning. My Levels slots live in `PlayerProgress.studioLevelsJson` (≤30).

### Challenge-a-Friend codec (`ChallengeInvite` / `SPLASHC1:`)

After Daily / Endless / Stage / Time Attack wins, **Challenge** builds:

```
SPLASHC1: + URL-safe Base64 JSON
{ v, mode, level, seed, score, time, acc, name }
```

Shared with the postcard PNG via `share_plus` (WhatsApp-friendly caption). Home → Challenge pastes a code (QR via `pretty_qr_code`), launches the same seeded stage, and shows a You vs Friend comparison. Last 20 entries live in `PlayerProgress.challengeHistoryJson`. Decode clamps fields and rejects unknown versions with a friendly message.

---

## Sensors & Devices

| Feature | Package | Notes |
|---------|---------|-------|
| Tilt aim | `sensors_plus` | Landscape accelerometer X delta |
| Gamepads | `gamepads` | Normalized axes/buttons |
| Wakelock | `wakelock_plus` | Keeps screen on in GameScreen |
| Vibration | `vibration` | Event haptics |

---

## Daily Systems

1. **Daily Challenge** — calendar seed shared globally; completion stamped `dailyCompletedDate`
2. **Daily Streak** — increments on new day play; day 3/7 grant free supplies
3. **Daily Scratch** — one foil card per `dailyScratchDate` (ad-gated unlock optional)

---

## App Shortcuts Channel

Android can cold-start into Daily or Endless via MethodChannel `com.drrank1.splash/shortcuts` → `getInitialShortcut`.
