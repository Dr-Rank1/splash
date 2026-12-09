# 02 — Architecture & Runtime Operation

## Bootstrap Sequence (`lib/main.dart`)

`main()` is async and does the following before `runApp`:

1. `WidgetsFlutterBinding.ensureInitialized()`
2. Lock orientation to **landscapeLeft / landscapeRight**
3. Enable **immersive sticky** system UI
4. Construct `ProgressRepository` and `await repo.load()` → `PlayerProgress`
5. Construct `SoundService` + `MusicService` and init in background (SoLoud; missing assets skipped)
6. Construct `AdService` and `ShaderService`; init both **without blocking** (`unawaited`)
7. Construct `LiveServices.noop()` immediately; `LiveServices.bootstrap()` upgrades Firebase/PGS **after** `runApp` (timeout-safe)
8. Optionally read Android app shortcut via MethodChannel `com.drrank1.splash/shortcuts` (`daily` / `endless`)
9. Launch `SplashApp` with all services injected

`SplashApp` is a `StatefulWidget` that:

- Owns the live `PlayerProgress` state
- Syncs SFX/haptics/volumes into `SoundService` + `MusicService`; pauses music on background
- Schedules debounced cloud upload on pause / progress changes; session_length telemetry
- Re-applies orientation when `allowPortrait` changes
- Persists every progress mutation via `repository.save`
- Wraps the tree in `ToastificationWrapper` + `MaterialApp` (`AppTheme.buildLight/Dark`, themeMode, locale)
- Registers `AppLocalizations` + Flutter global localization delegates (`en`, `sw`)
- Sets `home: HomeScreen(...)` (or onboarding when needed)

There is **no** global state library (no Riverpod/Bloc). Progress flows down through constructor callbacks (`onProgressChanged`).

## High-Level Component Diagram

```
┌─────────────────────────────────────────────────────────┐
│ SplashApp (progress owner + save)                       │
│  └─ HomeScreen                                          │
│       ├─ LevelSelectScreen ──► GameScreen               │
│       ├─ StatsSettingsScreen                            │
│       ├─ ShopScreen / LockerScreen                      │
│       └─ GameScreen (direct modes: endless/daily/lab…)  │
└─────────────────────────────────────────────────────────┘
                           │
           ┌───────────────┼────────────────┐
           ▼               ▼                ▼
   PhysicsEngine    Sound/MusicSvc    ProgressRepository
   (+ RigidPropWorld)  AdService         SharedPreferences
                     ShaderService
                     LiveServices (Auth/Cloud/PGS/Telemetry/RC/Crash)
```

## Directory Responsibilities

| Path | Role |
|------|------|
| `lib/models/game_models.dart` | All domain enums/classes: physics params, level config, particles, progress, results |
| `lib/data/levels.dart` | `LevelCatalog` — handcrafted + procedural stage builders |
| `lib/data/level_code.dart` | Encode/decode `SPLASH1:` Physics Lab share strings |
| `lib/engine/physics_engine.dart` | Deterministic droplet simulation & round state machine |
| `lib/engine/rigid_prop_world.dart` | forge2d world for knockable props |
| `lib/screens/*` | Navigable full-screen UI |
| `lib/widgets/*` | HUD, dialogs, overlays, controls |
| `lib/painters/*` | CustomPaint scene composition |
| `lib/services/*` | Persistence, audio, ads, shaders, share |
| `lib/theme/app_theme.dart` | Design tokens + `BathroomTheme` palettes |
| `shaders/*` | Fragment shaders for stream ribbon & ripples |
| `assets/sfx/*` | Wav one-shots and loops |
| `test/*` | Physics, progress, widget tests |

## Game Tick Loop (`GameScreen`)

`GameScreen` creates a `Ticker` in `initState` and every frame:

1. Compute `dt` from ticker elapsed deltas.
2. Decay UI-only timers (surge banner, camera shake on `GameHudBus`).
3. If phase is `playing`:
   - Apply keyboard / joystick / gamepad aim deltas
   - Call `_engine.step(dt)` (or slowed step during win slow-mo)
   - Update continuous stream audio from flow state
   - Drain `pendingEvents` into sound + shake
   - Detect win → blitz advance **or** 0.42s slow-mo → `_finalizeWin()`
   - Detect fail → `_handleAttemptFail()` (lives)
4. Sync quantized HUD `ValueNotifier`s and bump `frameTick` so **only** the painter / changed meters rebuild — **not** a full `GameScreen` `setState` every frame.
5. `setState` only on phase / overlay / structural UI changes.

See also [08-performance.md](08-performance.md).

Lifecycle:

- App pause/inactive → auto-pause (except sandbox) and stop flow
- `WakelockPlus.enable()` while on game screen
- Dispose cancels sensors, gamepad, ticker, engine, wakelock, showcase tour

## Coordinate System

`WorldMetrics` (fixed logical space):

| Constant | Value | Meaning |
|----------|-------|---------|
| `width` / `height` | 1000 / 560 | Logical canvas |
| `floorY` | 470 | Floor line for spills & props |
| `backWallX` / `leftWallX` | 965 / 30 | Side bounds |
| `ceilingY` | 20 | Top cull |
| `characterX` | 148 | Default character foot X |
| Aim angle clamp | −18° … 74° | Player aim |
| Force clamp | 0.18 … 1.00 | Power |

`WorldViewport.computeWorldRect` letterboxes this 16:9 world into the device canvas. Pointer → world conversion is in `WorldViewport.toWorld`.

## Level Configuration Shape

A stage is a single immutable-ish `LevelConfig` holding:

- Identity: `index`, `title`, `subtitle`, `hint`
- Presentation: `scene`, `targetKind`, `outfit`, `stance`
- Core physics: `PhysicsParams` (`density`, `thrust`, `spread`, `draft`, `grogginess`)
- Target geometry: `toiletX`, `bowlRimY`, `bowlHalfWidth`, lid/bob/slide params
- Quotas: `targetBowlDrops`, `bladderCapacity`, `maxMessDrops`, `patienceDrainPerSec`
- Gadgets: deflectors, bumpers, coin rings, waterwheel, moving blocker, portals, vents, gravity orbs, ice, bubbles, wind vane, sponge, dual target, physics props, boss flags

`PhysicsEngine` copies mutable runtime state from the config at construct / `resetForLevel`.

## Mode Dispatch

`GameScreen._buildLevel(index)` switches on `GameMode`:

| GameMode | Level source |
|----------|--------------|
| `campaignSingle`, `classicSurvival` | `LevelCatalog.forCampaignIndex` |
| `endless` | `endlessLevel` |
| `stealth` | `stealthStage` |
| `blitz` | `blitzTarget` |
| `daily` | `dailyChallenge(DateTime.now())` |
| `partyPass` | `endlessLevel(index+5, seed: 3030)` |
| `burstPuzzle` | `burstPuzzleStage` |
| `splitDuel` | `splitDuelStage` |
| `bossRush` | `bossRushStage` |
| `sandbox` | Campaign template + sandbox overlays (infinite resources) |

Engine flags set at construction:

- `stealthMode` ← stealth
- `burstMode` ← burst puzzle (charge & release)
- `splitDuelMode` ← simultaneous 2P
- `activeModifiers` ← Heat cards (campaign/endless only)

## Persistence Boundary

`ProgressRepository` serializes `PlayerProgress` as JSON under SharedPreferences key `splash_progress_v3`.

Owned by `SplashApp`; mutated by screens via `onProgressChanged`. Reset keeps control/settings preferences and clears stats unlocks via `resetStatsKeepSettings`.

## Service Boundaries

| Service | Sync / async | Failure handling |
|---------|--------------|------------------|
| `ProgressRepository` | async load/save | Corrupt JSON → `PlayerProgress.initial()` |
| `SoundService` / `MusicService` | async init; sync play | Missing assets skipped; `testMode` silences |
| `GameFeelController` | per-frame in GameScreen | Hit-stop/punch/shake; respects reducedMotion |
| `AdService` | async Unity init | No-op on web/desktop/`testMode` |
| `ShaderService` | async shader compile | Painters fall back to Canvas paths |
| `ShareService` | async share sheet | Thin wrapper around `share_plus` |

## Rendering Pipeline (one frame)

1. `GameScreen` builds a `Stack`: full-bleed `CustomPaint(BathroomPainter)` + HUD overlays.
2. `BathroomPainter`:
   - Draws scene backdrop (`SceneBackdrops`)
   - Draws character (`CharacterRenderer`) + hat/pet
   - Draws target (`TargetRenderer`) + gadgets
   - Draws stream particles (shader metaballs or Canvas fallback)
   - Draws ripples, callouts, puddles, rigid props
3. Flutter widgets composite telemetry, meters, FLOW button, pause, result overlay on top.

## Tests

| File | Covers |
|------|--------|
| `test/physics_engine_test.dart` | Emission, hits, fails, win math |
| `test/progress_repository_test.dart` | Serialize/deserialize round-trip |
| `test/widget_test.dart` | Smoke / widget wiring |

## Navigation Style

Custom `splashPageRoute` in `route_transitions.dart` — soft page transitions between home ↔ game / select / settings. Dialogs used for shop, how-to-play, arcade mode picker, heat cards, pause, sandbox panels.
