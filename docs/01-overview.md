# 01 — Game Overview

## What Splash! Is

**Splash!** is a bright daylight physics arcade game built with Flutter. The player controls a stylized character on the left side of a 16:9 stage and aims a pressurized liquid stream into a themed target on the right (toilet bowl, bush, campfire, basketball hoop, moon crater, etc.).

It is *not* a platformer or a puzzle grid. The core skill is **ballistic aiming**: angle, force, pressure, and reading environmental modifiers (wind, moving targets, mirrors, portals, ice, bosses).

Tone and presentation:

- Clean porcelain / sky-azure UI (`AppColors`)
- Cartoon daylight scenes with optional night themes
- Soft humor callouts (“BANK BULLSEYE!”, “MEOW!”, “SENSOR STUNNED!”)
- Monetization via optional rewarded/interstitial ads (Unity or AdMob), IAP (Remove Ads / packs), and a coin shop
- Optional live services (Firebase cloud save, Play Games leaderboards, analytics) — fully playable offline

Package identity:

| Field | Value |
|-------|-------|
| Flutter package name | `splash_arcade` |
| Android / shortcuts channel | `com.drrank1.splash` |
| App title | Splash! |
| Preferred orientation | Landscape (portrait optional via settings) |

## Core Player Fantasy

1. **Aim** — Set stream angle (−18°…74°) and force (0.18…1.00).
2. **Flow** — Hold (or toggle) FLOW to emit droplets; optional pressure modulates spray and muzzle speed.
3. **Hit gold** — Center hits are **bullseyes** that fill the target **1.5×** faster and build combo streaks.
4. **Manage resources** — Focus (patience), Tank (bladder), and Mess meters; don’t empty the tank or flood the floor.
5. **Clear stages** — Fill the bowl quota before failing; earn stars, coins, unlocks, and cosmetics.

## Primary Game Loop

```
Home
  ├─ Stages → Level Select (chapters × stages from LevelCatalog) → GameScreen
  ├─ Endless → procedural escalating rounds
  ├─ Daily → calendar-seeded challenge
  ├─ Arcade Modes → Survival / Stealth / Blitz / 2P / Boss / Burst / Gauntlet
  ├─ Level Studio → author / verify / share SPLASH2 codes
  ├─ Challenge-a-Friend → SPLASHC1 invites
  ├─ Physics Lab → sandbox with shareable QR courses
  ├─ Supply Shop → coins, boosts, cosmetics, scratch ticket
  └─ Stats & Settings → records, accessibility, controls
```

During a round (`GameScreen` + `PhysicsEngine`):

1. Tick runs at display refresh via Flutter `Ticker`.
2. Engine substeps physics at ≤ 1/120 s.
3. Engine emits `EngineEvent`s → `SoundService` / `MusicService` + `GameFeelController` (hit-stop, punch, shake, combo juice) / banners.
4. Win → brief slow-mo → `LevelResult` → coin/star/achievement updates → result overlay.
5. Fail → lose a life (heart); out of lives → game over / continue options.

## Win Conditions (summary)

| Mode | Win condition |
|------|----------------|
| Campaign / Survival / Endless / Daily / Stealth / Boss / Burst | Fill `bowlProgress` ≥ `targetBowlDrops` (dual targets need both halves) |
| Split Duel | First of P1/P2 to fill personal duel meter to 100% |
| Blitz | Survive 60s; maximize cleared micro-targets (each clear adds time) |
| Sandbox (Physics Lab) | No win fail — infinite tank/mess for experimentation |

## Fail Conditions (summary)

| Reason | Trigger |
|--------|---------|
| `patienceOut` | Focus meter hits 0 while not flowing |
| `messOverflow` | Floor/wall spills ≥ `maxMessDrops` |
| `bladderEmpty` | Tank empty and no particles left in air |
| `wokeSleeper` | Stealth noise meter hits 100% |
| `blitzTimeUp` | 60s Blitz clock expires |

## Stars (campaign scoring)

Computed in `PhysicsEngine.buildWinResult()`:

| Stars | Requirements |
|-------|----------------|
| 1 | Any clear |
| 2 | Accuracy ≥ 68% **and** mess ≤ 45% |
| 3 | Accuracy ≥ 82% **and** mess ≤ 24% **and** time ≤ 18s |

Score formula (clamped 100–9999):

```
900*stars + round(acc*700) + round((1-mess)*400) + round(patience*350) + bonusPoints
```

## Content Scope

- **36 handcrafted stages** across 6 chapters (campaign 1–24, trick puzzles 25–30, gadgets/bosses 31–36)
- **24 scene environments** (`LevelScene`) and **24 target kinds** (`TargetKind`)
- **11 outfits**, **6 stances**, unlockable hats / stream styles / pets / room themes
- Multiple arcade variants with dedicated level generators in `LevelCatalog`
- Rigid-body props via forge2d (ducks, cups, beach balls, seesaws)
- GPU stream + ripple shaders

## Design Pillars Visible in Code

1. **Readable physics** — Analytic aim-to-point solver, optional trajectory ghost, telemetry HUD.
2. **Escalating toys** — Early levels teach aim; later add wind, lids, mirrors, portals, ice, bosses.
3. **Retention systems** — Daily seed, streak supplies, achievements, mastery ranks, heat modifiers (+30% coins).
4. **Accessibility** — Reduced motion, toggle/auto flow, tilt aim, joystick, portrait option, trajectory hint.
5. **Shareability** — `SPLASH1:` Physics Lab codes as QR + share sheet.

## Related Docs

- How the tick / services wire up → [02-architecture.md](02-architecture.md)
- Exact sim rules → [03-game-logic.md](03-game-logic.md)
- Stage list & modes → [04-levels-and-modes.md](04-levels-and-modes.md)
