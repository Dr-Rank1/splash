# 08 — Performance

Splash! targets a steady **60 fps** on budget Android phones (2–4 GB RAM, Android 9+, 60 Hz displays). Gameplay results must stay identical when optimizing.

## What Changed (this pass)

| Area | Change |
|------|--------|
| Engine RNG | Optional injectable `Random? rng` alongside `randomSeed` (defaults unchanged) |
| Regression | `test/engine_regression_test.dart` locks scripted seeded shots for stages 1, 4, 12, 26, 31, 35 |
| Frame rebuilds | `GameScreen` no longer `setState`s every frame; `BathroomPainter` uses `repaint: GameHudBus.frameTick` |
| HUD | Quantized `ValueNotifier`s + `ListenableBuilder` / `RepaintBoundary` per cluster |
| Backdrop | `BackdropCache` records a static `ui.Picture` keyed by scene/size/theme/clock hour |
| Particles | `StreamParticle` pool + in-place compact; gadget early-outs (empty lists / bbox) |
| Quality | `GraphicsQuality` + `QualityService` with Auto frame-timing sample |
| Startup | `main()` only awaits progress load + orientation; sound/ads/shaders `unawaited` |
| Dev tools | FPS overlay in `kDebugMode`, or 5 taps on Settings version text |

## Graphics Quality Tiers

| Tier | Stream | Weather | Atmosphere / polish* | Ghost / Fog | Burst/ripple/decal caps | Shader segments |
|------|--------|---------|----------------------|-------------|-------------------------|-----------------|
| **Low** | Canvas only | Off | Off | Off | ~40% of high | 0 |
| **Medium** | Shader | On | On | Fog on; race ghost on; best-shot arc off | ~40% of high | 14 |
| **High** | Shader | On | On | On (race ghost + best-shot arc) | Full (90 / 10 / 48) | 28 |
| **Auto** | Starts Medium; samples first ~3s of each round via `SchedulerBinding.addTimingsCallback`. Downgrades when p90 frame time stays above ~16–18 ms; upgrades rarely when clearly under budget. |

\*Atmosphere / polish = `Fx.sceneAtmosphere` (parallax, ambient critters, rays, vignette), `Fx.contactShadows`, `Fx.characterPolish`, `Fx.targetPolish`, `Fx.impactPolish`. Static backdrops stay cached via `BackdropCache`; animated layers redraw cheaply without `saveLayer`.

Set the preference in **Stats & Settings → Graphics Quality**. Stored in `PlayerProgress.graphicsQuality` (JSON key `graphicsQuality`, default `auto`).

Later features should gate FX with:

```dart
quality.allows(Fx.weather) // etc.
quality.allows(Fx.sceneAtmosphere)
```

## How to Profile on a Real Device

1. Build **profile** mode (not debug — debug is not FPS-representative):

```bash
flutter run --profile
```

2. Open **Flutter DevTools → Performance**.
3. Record while playing a busy stage (e.g. 31 Portal, 25 Pinball, Blitz).
4. Confirm:
   - UI thread frame build mostly under ~8 ms
   - Raster under ~8 ms
   - No repeated full-tree rebuild spikes each frame from `GameScreen`
5. Optional: enable the in-app overlay (debug build, or 5 taps on `Splash! 1.1.0+2` in Settings) for live FPS / build / raster / particle count.

## Hot Paths to Keep Cheap

- `PhysicsEngine.step` / particle loop — no per-frame closures or new lists; pool droplets
- `BathroomPainter.paint` — replay cached backdrop; reuse `Paint`s; avoid `saveLayer` / `BackdropFilter` on the playfield
- HUD — only rebuild when quantized values change
- Honor `reducedMotion` and `QualityService` for every new animation / weather layer

## Regression Gate

Before merging physics or scoring changes:

```bash
flutter test test/engine_regression_test.dart
```

If intentional outcome changes are required, update the frozen baselines in that file and document why in the PR / task notes.

## Release size

```bash
# Obfuscated AAB (see docs/play-store-checklist.md)
flutter build appbundle --release --obfuscate --split-debug-info=build/debug-info
```

Release builds enable R8 minify + resource shrink (`android/app/proguard-rules.pro` keeps ad/Firebase/billing entry points). Snapshot (2026-12-09 Africa/Nairobi): debug APK **203.5 MB** → release AAB **78.2 MB**. Re-measure after dependency or asset changes; record numbers in `docs/play-store-checklist.md`.
