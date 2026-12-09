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

Bottom: How to Play + feature-flag `HomeEventBanner` (off by default). Theme cycle moved out of Home (Locker/Settings).

| Control | Opens |
|---------|-------|
| PLAY | `GameScreen(campaignSingle, next unlocked stage)` via **WaterWipe** |
| Stages | `LevelSelectScreen` (WaterWipe) |
| Endless / Daily / Lab / Split Duel | matching `GameScreen` modes |
| Arcade | full-screen `ArcadeModeScreen` grid (rules, difficulty, How it works sheet) |
| Shop / chest | `SupplyShopDialog` |
| Settings | `StatsSettingsScreen` |
| How to Play | `HowToPlayDialog` (+ optional Live Tour) |

Android shortcuts: `initialShortcut` `daily` / `endless` still auto-launch on first frame.

Transitions: `waterWipePageRoute` for Home→Game / Home→Level Select / Arcade; `splashPageRoute` elsewhere. Reduced motion → fade.

### LevelSelectScreen (chapter map)

Illustrated map under `lib/screens/level_select/` (orchestrator: `level_select_screen.dart`).

- Chapter count / stages-per-chapter / max stars derived from `LevelCatalog` (never hard-coded 6/36/108)
- Swipeable chapters + arrow buttons + icon tab strip + `SmoothPageIndicator`
- Soft cached `SceneBackdropRenderer` picture + chapter gradient
- Stage nodes on an S-curve path (dashed unfinished / solid gold completed); states locked / current / completed
- Tap opens **Stage Card** (right panel landscape, bottom sheet portrait): preview, title/subtitle/hint, mastery, 3★ requirements with checkmarks, best accuracy, ghost-arc chip, Heat tray, PLAY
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
 ├─ Top-left: TelemetryHud (physics readouts)
 ├─ Top-center: TopCenterBadge (title, hearts, combo/mode)
 ├─ Top-right: pause / lid / coins / pouch affordances
 ├─ Bottom-left: BottomMetersHud (fill, tank, mess, supplies)
 ├─ Bottom-right: FlowControls (FLOW hold/toggle, pressure)
 ├─ Optional JoystickAim overlay
 ├─ Pause / result / sandbox panels as overlays
 └─ Showcase tour targets when startTour
```

Phases (`GamePhase`): `playing`, `paused`, `won`, `lostAttempt`, `gameOver`.

### StatsSettingsScreen

Two-column (wide) or stacked layout:

**Stats card**

- Coins, stars, highest unlock, flushes
- Endless / Blitz / Boss Rush / Daily streak records
- Achievement sticker list
- Target mastery ranks (Rookie→Bronze→Silver→Gold by hit counts)
- `fl_chart` accuracy overview across chapters

**Settings card**

Toggles / prefs:

- SFX, Haptics
- Toggle Flow Mode, Auto-Flow on Aim, Pressure Flow
- Tilt to Aim, Joystick Aim
- Remember Last Aim, Touch Anywhere Aim
- Show Trajectory Hint, Reduced Motion
- Real Clock Sky, Allow Portrait, Auto Advance
- Theme picker (unlock-aware)
- Reset stats (keeps settings)

### Result Overlay (`result_overlay.dart`)

Shown on win / game over:

- Stars, accuracy, mess, time, score, coins earned
- Confetti on strong wins
- Fortune wheel jackpot after some victories
- Achievement callouts
- Replay scrub of captured frames
- Share result via `ShareService`
- Actions: Retry, Next, Home, Continue (ad/supply), Party handoff messaging

### Supply Shop Dialog (`supply_shop_dialog.dart`)

Tabs / sections roughly:

1. **Boosts** — buy Extra Time / Extra Chance / Steady Aim / Reserve Tank with coins (stock caps)
2. **Cosmetics** — hats, stream styles (incl. custom dye color picker), pets, paid themes
3. **Loadouts** — save/apply quick cosmetic presets
4. **Daily Scratch** — `scratcher` foil card once/day (optionally unlocked via rewarded ad)
5. **Rewarded coins** — watch ad → +25 coins

### How To Play

Four tip tiles: Aim & Force, Bullseye 1.5×, Stage Physics, Lids & Bank Mirrors. Optional **Live Tour** launches ShowcaseView on GameScreen HUD elements.

---

## In-Game HUD Widgets

### TelemetryHud

Compact physics readout: density, thrust, spread, draft arrows, surge banner awareness — helps players adapt when conditions shift.

### TopCenterBadge

Mode-aware title string + heart row + combo chip. Special cases:

- Endless shows streak score
- Blitz shows cleared count + countdown
- Split Duel shows P1% vs P2%
- Party shows whose turn

### BottomMetersHud

- Liquid circular indicators for target fill & tank
- Mess bar
- Optional secondary fill (dual) and stealth noise
- Collapsible **Supply Pouch** listing usable mid-round boosts

### FlowControls

- Large FLOW button (hold or toggle depending on settings)
- Burst charge visualization in burst mode
- Optional pressure slider/gesture when pressure flow enabled
- Angle/force micro-readouts

### Tactile UI

Shared spring buttons / clean cards used across home, shop, settings for consistent press feedback.

---

## Input Model

Multiple parallel input paths feed the same `PhysicsEngine.setAim` / `isFlowing`:

| Input | Behavior |
|-------|----------|
| Drag aim knob / anywhere | Sets angle+force; optional auto-flow while dragging |
| Tap world point | `solveAimForWorldPoint` if touch-anywhere on |
| FLOW button | Hold/toggle stream or charge burst |
| Keyboard WASD / arrows | Continuous angle/force nudge |
| Accelerometer | Tilt delta on landscape X when enabled |
| On-screen joystick | Analog aim when `joystickAim` |
| Gamepad | Left stick aim, triggers flow, A flow, X/Y lid, B retry, Start pause |
| Split duel P2 | Second set of controls on right side |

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
| Trajectory Hint | Draws ballistic ghost stub |
| Toggle Flow | Latch FLOW instead of hold |
| Auto-Flow on Aim | Streams while dragging aim |
| Portrait | Adds portraitUp orientation |

---

## Route Transitions

`splashPageRoute` provides a branded page route animation between major screens so navigation feels arcade-smooth rather than default Material slide-only.
