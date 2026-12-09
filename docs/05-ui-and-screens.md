# 05 — UI, Screens & Controls

Splash! uses the **Splash Glass** design system: aqua-to-azure gradients, frosted-glass cards, gel buttons, Fredoka + Nunito type, and soft colored shadows. Screens still compose via Theme / `AppColors` / `TactileButton` (which now delegates to `SplashButton`).

Default layout assumption: **landscape**. Portrait can be enabled in settings.

---

## Localization (en + sw)

| Piece | Location |
|-------|----------|
| ARB catalogs | `lib/l10n/app_en.arb` (template), `lib/l10n/app_sw.arb` |
| Generated | `lib/l10n/app_localizations*.dart` via `l10n.yaml` + `flutter: generate: true` |
| Helpers | `lib/l10n/l10n_ext.dart` — `context.l10n`, level/supply/achievement resolvers |
| Review list | `docs/l10n-review.md` (uncertain Kiswahili) |
| Language setting | `PlayerProgress.localeCode` (`null` = system, `en`, `sw`) in Settings |

`MaterialApp` wires `localizationsDelegates`, `supportedLocales`, and `locale` from progress. Engine callouts use `CalloutId` (no l10n import); painters resolve via `context.l10n.callout`. Level catalog keeps English fallbacks; UI uses `level_<n>_title` keys.

---

## Design system (Splash Glass)

| Piece | Location |
|-------|----------|
| Tokens (`ThemeExtension`) | `lib/ui/tokens/splash_tokens.dart` — access via `context.tokens` |
| Components | `lib/ui/components/*` (barrel: `lib/ui/ui.dart`) |
| ThemeData light/dark | `AppTheme.buildLight()` / `buildDark()` |
| Legacy color aliases | `AppColors` (light Splash Glass palette) |
| App theme mode | `PlayerProgress.uiThemeMode` (`system` / `light` / `dark`) |
| In-game room palettes | `BathroomTheme` / `RoomThemePalette` — **unchanged**, separate from UI theme |
| Debug gallery | `lib/screens/dev/design_gallery_screen.dart` — long-press version text in Settings (debug only) |

**Tokens:** canvas/surface/glass/ink/accents, hero/reward/night/danger gradients, 4pt spacing, radii sm/md/lg/pill, motion 120/200/320/500 ms (honor `reducedMotion` / `MediaQuery.disableAnimations`).

**Components:** `SplashButton` (primary gel / secondary glass / danger / ghost), `SplashIconButton`, `GlassCard`, `SplashDialog` (scale+fade scrim, no playfield blur), `SplashBottomSheet`, `CurrencyPill`, `StarRow`, `FancyProgressBar`, `SectionHeader`, `SplashBadge`, `SegmentedTabs`, `SettingTile`, `EmptyState`, `ShimmerSkeleton`, `SplashToast`.

**Typography:** Fredoka (display/headings/buttons), Nunito (body); tabular figures on captions/currency.

Individual screen redesigns onto these components come in later tasks; this pass wires ThemeData + aliases so existing screens inherit the new look.

---

## Screen Map

### HomeScreen (`lib/screens/home_screen.dart` + `lib/screens/home/*`)

Purpose: brand hub + mode launcher (Splash Glass redesign).

Visual layers:

1. Dimmed live `BathroomPainter` preview (equipped hat/pet/stream; parallax via accelerometer unless reducedMotion / Low graphics)
2. Soft canvas gradient + drifting `OMeshGradient`, floating droplets, soft vignette
3. Bottom `WaveWidget` horizon
4. Left: animated **Splash!** logo + rotating localized quip + equipped preview
5. Right: giant gold **PLAY** (continues `highestUnlockedLevel`) + snapping mode carousel

Top bar: player chip (stars `earned/maxStars`, chapter), `CurrencyPill` → Shop, bag, Settings, daily chest (red dot when scratch claimable).

Bottom: mission peek + login claim dots (`HomeMissionPeek`), How to Play + feature-flag `HomeEventBanner` (off by default). Top chip shows player **level ring** (XP). Theme cycle moved out of Home (Locker/Settings).

| Control | Opens |
|---------|-------|
| PLAY | `GameScreen(campaignSingle, next unlocked stage)` via **WaterWipe** |
| Stages | `LevelSelectScreen` (WaterWipe) |
| Endless / Daily / Lab / Split Duel | matching `GameScreen` modes |
| Arcade | full-screen `ArcadeModeScreen` grid (rules, difficulty, How it works sheet) |
| Shop / chest | `ShopScreen` (Free tab for chest) / `LockerScreen` |
| Settings | `StatsSettingsScreen` |
| How to Play | `HowToPlayDialog` (+ Replay tutorial coach marks) |
| First-run | `OnboardingFlow` when `onboardingVersion` < current |

Android shortcuts: `initialShortcut` `daily` / `endless` still auto-launch on first frame.

Transitions: `waterWipePageRoute` for Home→Game / Home→Level Select / Arcade; `splashPageRoute` elsewhere. Reduced motion → fade.

### LevelSelectScreen (chapter map)

Illustrated map under `lib/screens/level_select/` (orchestrator: `level_select_screen.dart`).

- Chapter count / stages-per-chapter / max stars derived from `LevelCatalog` (never hard-coded 6/36/108)
- Swipeable chapters + arrow buttons + icon tab strip + `SmoothPageIndicator`
- Soft cached `SceneBackdropRenderer` picture + chapter gradient
- Stage nodes on an S-curve path (dashed unfinished / solid gold completed); states locked / current / completed
- Tap opens **Stage Card** (right panel landscape, bottom sheet portrait): preview, title/subtitle/hint, mastery, 3★ requirements with checkmarks, side-quest medals, best accuracy, ghost-arc chip, Heat tray, **Race my ghost** / **Time Attack** toggles, PLAY
- Home carousel includes **Challenge** → paste `SPLASHC1:` code / QR / recent challenge history
- Home **Level Studio** (ex Physics Lab) → My Levels hub, editor (palette / canvas / physics), import `SPLASH2:`/`SPLASH1:`, Play shared level screen
- Chapter header: stars progress bar + chests at 9★ / 18★ (`EconomyConfig`, claim keys in `PlayerProgress.claimedChapterChests`)
- Unlock rule unchanged: `LevelCatalog.isStageUnlocked` (`index > campaign.length` **or** `index <= highestUnlockedLevel`)
- Heat Cards: bottom sheet with flip-style visual cards; same `activeModifiers` persistence

### GameScreen

Full interactive playfield. Structure:

```
Stack
 ├─ Focus / Keyboard listener
 ├─ CustomPaint BathroomPainter (world)
 ├─ Optional weather particles (newton_particles)
 ├─ Top-left: PauseLidControls (pause + lid)
 ├─ Top-center: StageStrip (fading title, hearts, combo tiers, mode line)
 ├─ Top-right: CurrencyPill + supply pouch toggle
 ├─ ConditionsStrip (wind/gravity/density chips; expands on tap; surge flash)
 ├─ Bottom-left: MetersCluster (liquid fill gauge, tank/mess/noise bars)
 ├─ Bottom-right: FlowCluster (88dp gel FLOW, patience ring, pressure slider)
 ├─ SupplyPouchTray + optional SupplyFlyBurst
 ├─ GadgetTipCard (first-time portal/mirror/ice/… tips)
 ├─ Optional JoystickAim overlay (mirrors with leftHanded)
 ├─ Pause menu (SplashDialog-style) / result / sandbox overlays
 └─ Showcase tour targets when startTour
```

HUD scale (`PlayerProgress.hudScale`, 0.8–1.3) and `leftHanded` (mirrors bottom clusters) live in Settings. Non-critical chrome fades to ~45% opacity while flowing. Each cluster rebuilds from its own `GameHudBus` ValueListenables.

Phases (`GamePhase`): `playing`, `paused`, `won`, `lostAttempt`, `gameOver`.

### StatsSettingsScreen (Profile & Settings)

Left-rail layout (vertical ≥620px wide, horizontal rail when narrow), Splash Glass tokens + `SettingTile` rows.

**Profile rail**

- Header: equipped character preview, editable display name (1–16 local chars), total-stars ring, flushes, play time (`totalPlaySeconds`), join date
- Records: Endless / Blitz / Boss Rush / Daily streak (+ coins, highest level, stickers)
- Accuracy by chapter (`fl_chart` bars, derived from `LevelCatalog`)
- Target Mastery rings (Rookie→Gold) with hits-to-next
- Daily activity heat-map (last 8 weeks from capped `dailyHistory`)
- Achievements gallery (locked silhouettes, measurable progress bars, reward amounts)

**Settings rails**

- Gameplay, Controls, Audio, Display, Accessibility, Language, Data & Privacy, About
- Display: UI theme, graphics quality, HUD scale, left-handed, real clock sky, allow portrait, reduced motion
- Audio: Master/Music/SFX/Ambience volumes (stored now), haptics intensity, SFX toggle
- Data & Privacy: export/import JSON (`ProgressCodec`), type-`RESET` confirm for stats wipe (keeps settings), analytics consent (stored), privacy + support links
- About: version/build (`package_info_plus`), licenses, credits; 5-tap version still toggles perf overlay
- All existing prefs map into these categories; changes apply immediately via `onProgressChanged`

### Result Overlay (`result_overlay.dart` + `lib/widgets/result/`)

Reward ceremony on win / tailored loss / game-over continue:

- **Win sequence** (tap to skip, ≤4.5s, shortened under reduced motion): stage banner → stars pop with sparkle/sfx → score count-up → stat chips (accuracy, mess, time, best combo, bullseye) with NEW BEST ribbons → coins fly into `CurrencyPill` → XP bar (`ResultXpBar` in `ResultXpBarSlot`) → achievements. Level-up celebration dialog when levels are crossed.
- Confetti / coin shower when ≥2★ or a new best
- Fortune wheel is an optional **Bonus spin** (free on 3★ / Daily / Boss Rush, else rewarded ad)
- **2× coins** rewarded-ad button (one use per result)
- Branded 1080×1080 share card (`RepaintBoundary` → PNG → `share_plus` XFile; text fallback)
- Collapsible **Watch replay** scrubber
- Chapter-unlocked celebration card when clearing unlocks a new chapter
- **Lost attempt**: fail cause chip (patience/mess/tank/noise), gadget-aware tip table, hearts remaining, big Retry
- **Game over**: Continue (Extra Chance supply or rewarded ad), Restart stage, Home
- Design tokens, gradient glow panel, Semantics throughout
- Actions: Next (gold), Retry, Home, Share, Party handoff messaging

### Shop (`shop_screen.dart`) + Locker (`locker_screen.dart`)

Full-screen Shop replaces the old supply dialog. Left rail tabs:

1. **Featured** — 3 daily rotating cosmetic offers seeded by calendar date, with countdown
2. **Boosts** — Extra Time / Extra Chance / Steady Aim / Reserve Tank with stock/cap bars
3. **Cosmetics** — Hats / Streams / Pets / Themes sub-tabs; rarity frames; NEW / owned / equipped; live `CharacterRenderer` preview with Buy/Equip (or Get coins → Free tab)
4. **Coins** — hidden until a later IAP prompt (`showIapTab`)
5. **Free** — rewarded coins (+25 via `EconomyConfig`) and Daily Scratch ticket

**Locker** (Home entry): owned cosmetics grid, 4 named loadout slots, bathroom theme cycle, stickers, same live preview + custom dye.

Coin costs, supply caps and reward amounts live in `EconomyConfig` (legacy values preserved). Scratch prize types: `lib/widgets/shop/scratch_prize.dart`.

### First-run onboarding (`OnboardingFlow`)

Shown when `PlayerProgress.onboardingVersion` < `OnboardingConfig.currentVersion`. Existing saves without the key migrate as already complete.

1. Animated logo splash  
2. Three swipe cards (Aim / Flow / Score) with Skip  
3. Interactive tutorial in real `GameScreen` (`tutorialMode`) with non-blocking `CoachMarkLayer` (aim → FLOW → bullseye → win). Relaxed patience; cannot fail.  
4. Control-scheme picker (Slingshot / Knob / Tap) with live preview  
5. Accessibility quick picks (reduced motion, larger HUD, haptics)  
6. Home with pulsing PLAY  

`CoachMarkController` is shared with first-time HUD gadget tips. Steps are skippable; `onboardingStep` resumes mid-flow. How to Play → **Replay tutorial** reopens the interactive coach tutorial.

### How To Play

Four tip tiles: Aim & Force, Bullseye 1.5×, Stage Physics, Lids & Bank Mirrors. **Replay tutorial** launches the coach-mark GameScreen tutorial (replaces ShowcaseView as the default new-player path).

---

## In-Game HUD Widgets

Logic helpers live in `lib/hud/hud_logic.dart` (combo tiers x5/x10/x15/x25, warning thresholds 20%/80%, gadget tip ids). Widgets under `lib/widgets/hud/`.

### ConditionsStrip

Icon chips for wind (animated arrow), gravity, and density/thrust/spread when they differ from baseline or after a surge. Tap expands the full readout; `physicsShifted` flashes a SURGE banner.

### StageStrip

Stage title fades after ~3s; animated hearts; combo chip pops/grows by tier; mode-specific line (Endless / Blitz urgency pulse last 10s / Duel / Party / Stealth noise).

### MetersCluster

Large circular liquid gauge (dual half-ring when needed) + slim Tank/Mess/(Noise) bars with warning pulse under 20% tank/patience and over 80% mess. Patience itself rings the FLOW button.

### FlowCluster

88dp glossy gel FLOW with patience arc, latched-toggle styling, burst charge ring, docked pressure slider, angle/force micro-chips.

### Supply pouch & tips

Top-right pouch toggle opens a sliding glass tray; using an item flies an icon toward the meters. First appearance of each gadget type shows a dismissible tip; `seenGadgetTips` persists on `PlayerProgress`.

### Pause menu

Resume, Restart, quick toggles (SFX, Haptics, Trajectory, Graphics), How to Play, Quit, plus stage name and best stats.

### Tactile UI

Shared spring buttons / clean cards used across home, shop, settings for consistent press feedback.

---

## Input Model

`PlayerProgress.aimScheme` selects the primary aim style (`knob`, `slingshot`, `tapToAim`, `joystick`). New installs default to **slingshot**; existing saves migrate from legacy `joystickAim` / `touchAnywhereAim`. Tilt remains an add-on. Sensitivity (0.5–2.0) and smoothing apply to joystick, keyboard, and tilt.

| Input | Behavior |
|-------|----------|
| Slingshot | Drag in left ~60% of world; pull opposite to shot; elastic band + dotted preview |
| Knob | Drag aim knob / nearby; optional auto-flow while dragging |
| Tap to aim | `solveAimForWorldPoint` on tap |
| Joystick | On-screen analog stick |
| FLOW button | Hold/toggle stream or charge burst (always separate) |
| Keyboard WASD / arrows | Continuous angle/force nudge |
| Accelerometer | Tilt delta on landscape X when enabled |
| Gamepad | Left stick aim, triggers flow, A flow, X/Y lid, B retry, Start pause |
| Split duel P2 | Second set of controls on right side |

**Assist / hint / retry:** Relaxed play copies the level config (patience ×0.5, half-width ×1.15, mess ×1.25), caps stars at 2 with `assistUsed`. After 2 fails a Hint chip (15 coins or rewarded ad) shows a 6s arc; after 4 fails assist is gently suggested. Lost-attempt Retry is instant (<300 ms) and keeps last aim.

Lid: tap closed toilet/throne (or gamepad X/Y) → `toggleLid`.

Pause: freezes phase (engine not stepped as playing). Auto-pauses on app background.

---

## Visual Feedback Channels

- Floating callouts in world space
- Camera shake on surges / fails / hard collisions
- Target hit pulse + water ripples (shader)
- Bumper pulse scales
- Flush animation progress after win
- Toastification for coins, stickers, scratch prizes
- Confetti / fortune wheel on result

---

## Accessibility & Comfort

| Setting | Effect |
|---------|--------|
| Reduced Motion | Skips heavy anim; win slow-mo skipped; showcase scale off |
| Trajectory Hint | Draws wind-aware dotted arc; ghost best-shot in violet |
| Color mode | normal / deuteranopia / protanopia / tritanopia stream remaps |
| High-contrast HUD | Stronger borders/ink |
| Haptic intensity | off / low / normal / strong |
| Text scale | Layouts tolerate up to 1.3 |
| Toggle Flow | Latch FLOW instead of hold |
| Auto-Flow on Aim | Streams while dragging aim |
| Portrait | Adds portraitUp orientation |
| Semantics | Interactive chrome (coins pill, shop, mode cards, settings) exposes labels; menus use standard focus traversal |
| Contrast | Light-theme body `ink` on `canvas` targets ≥ 4.5:1 (audited in `test/responsive_a11y_audit_test.dart`) |

Cloud backup card (Settings + after stage 5) and Leaderboards (when Play Games signed in) live on Home / Data & Privacy.

---

## Route Transitions

`splashPageRoute` provides a branded page route animation between major screens so navigation feels arcade-smooth rather than default Material slide-only.
