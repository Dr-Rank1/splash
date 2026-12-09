# Splash! — Game Documentation

This folder documents **Splash!** (`splash_arcade`, package `com.drrank1.splash`) — a landscape Flutter physics arcade game about aiming a liquid stream into themed targets.

Version documented: **1.1.0+2** (from `pubspec.yaml`).

## Docs Index

| File | Contents |
|------|----------|
| [01-overview.md](01-overview.md) | What the game is, core fantasy, player loop, tech stack |
| [02-architecture.md](02-architecture.md) | App bootstrap, folder layout, data flow, tick loop |
| [03-game-logic.md](03-game-logic.md) | Physics engine, particles, win/fail, scoring, gadgets |
| [04-levels-and-modes.md](04-levels-and-modes.md) | 36 stages, 6 chapters, arcade modes, procedural generators |
| [05-ui-and-screens.md](05-ui-and-screens.md) | Screens, HUD, controls, overlays, shop, settings |
| [06-systems.md](06-systems.md) | Progress save, cosmetics, achievements, audio, ads, sharing |
| [live-services-setup.md](live-services-setup.md) | Manual Firebase + Play Games setup (optional; app runs without it) |
| [CHANGELOG.md](CHANGELOG.md) | Version history for QA / store |
| [play-store-checklist.md](play-store-checklist.md) | Listing assets, Data Safety, release build command |
| [audio-needs.md](audio-needs.md) | Music/ambience file list, loudness, loop briefs (assets not shipped yet) |
| [07-rendering.md](07-rendering.md) | Painters, shaders, themes, characters, targets, VFX |
| [08-performance.md](08-performance.md) | 60fps budget pass, quality tiers, DevTools profiling |
| [l10n-review.md](l10n-review.md) | Kiswahili strings needing casual Kenyan tone review |

## Quick Mental Model

```
Player aims angle + force → holds FLOW → droplets emit
  → ballistic physics + wind/gadgets/collisions
  → land in target (fill gauge) or miss (mess / noise)
  → fill quota → stars + coins → unlock next stage / cosmetics
```

Everything runs in a fixed logical world of **1000×560** units (16:9), mapped to the device screen by `WorldViewport`.

## Source Map (high level)

```
lib/
  main.dart                 App entry, orientation, services
  models/game_models.dart   Domain types (levels, progress, particles…)
  data/levels.dart          Stage catalog + procedural modes
  data/level_code.dart      SPLASH1: QR course codec
  engine/physics_engine.dart Custom ballistic droplet sim
  engine/rigid_prop_world.dart forge2d knockable props
  screens/                  Home, Game, Level Select, Stats
  painters/                 Scene / character / target drawing
  widgets/                  HUD, shop, result overlay, controls
  services/                 Save, sound, ads, shaders, share
  theme/app_theme.dart      Colors + bathroom themes
shaders/                    liquid_stream.frag, water_ripple.frag
assets/sfx/                 One-shot + loop SFX wavs
```
