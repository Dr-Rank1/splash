# 07 — Rendering, Themes & Visual FX

Splash! draws almost all gameplay visuals with Flutter `CustomPainter`s layered over a fixed 1000×560 world, then composites Material HUD widgets on top. Design tokens live in `lib/ui` (`SplashTokens`); release builds tree-shake icon fonts aggressively.

---

## Painter Stack

### BathroomPainter (`lib/painters/bathroom_painter.dart`)

Orchestrator. Responsibilities:

1. Compute letterboxed world rect (`WorldViewport`)
2. Apply optional camera shake transform
3. Paint scene backdrop for `engine.level.scene`
4. Paint environmental gadgets (mirrors, bumpers, portals, ice, vents, etc.)
5. Paint character + cosmetics + companion pet
6. Paint target(s) with fill/lid/pulse state
7. Paint rigid prop snapshots from forge2d
8. Paint stream (shader ribbon or Canvas droplets)
9. Paint ripples, bursts, puddles, callouts, aim arrow, trajectory ghost
10. Fog overlay when Foggy Mirror heat card active

Also exposes helpers:

- `WorldViewport.toWorld` / `computeWorldRect`
- `WorldViewport.arrowKnobWorld` for aim handle position

### SceneBackdrops (`scene_backdrops.dart`) + `SceneAtmosphere`

Per-`LevelScene` illustrator: walls, skies, props silhouettes, weather cues (snow, volcano glow, stadium lights, lunar surface, etc.). Can respect `realClockSky` for time-of-day tinting. Uses `RoomThemePalette` colors when the scene is bathroom-like; outdoor scenes have their own palettes keyed by scene enum.

Medium/High overlay (`scene_atmosphere.dart`): 3-layer parallax drift, ambient critters (birds / fireflies / bubbles / snow / embers / steam), soft light rays, screen vignette, contact shadows. Backdrops extend past the 1000×560 world via padded `minX`/`maxX` so ultra-wide letterbox sides stay filled. Static props remain in `BackdropCache`; atmosphere redraws each frame without `saveLayer`.

### CharacterRenderer (`character_renderer.dart`)

Draws the player avatar:

- Outfit skins (`CharacterOutfit`) — pajamas, hiker, camper, hoodie, sailor, worker, casual, chef, festival, astronaut, king (detail accents on Medium+)
- Stance pose offsets from engine foot/hip; squash/stretch when flowing or leaning hard
- Equipped hat overrides stage-default headgear (layered cleanly over face)
- Companion pet perch with richer idle sway + cheer/panic reactions
- `CharacterMood` faces (calm / focused / panic / joy / oops / relief) with blinks + eye tracking

### TargetRenderer (`target_renderer.dart`) + `LiquidSurface`

Draws each `TargetKind` with:

- Rim / bowl geometry aligned to `currentToiletX` / `currentBowlRimY`
- Animated sine liquid fill + micro-bubbles + fill tint + almost-full gold glow (`LiquidSurface`)
- Hit squash + rim shine; hinged lid articulation; richer flush swirl on win
- Bullseye gold ring + foam flecks on ripples
- Dual secondary target
- Boss-specific overlays (sensor eye, carousel bowls)

---

## Stream Rendering

### GPU path — `shaders/liquid_stream.frag`

Uniforms:

- `uSize`, `uWorldRect` — map fragment → world
- `uTime` — caustic animation
- `uCount`, `uSegs[28]` — up to 28 segment endpoints from consecutive particles
- `uThickness`, `uEdgeColor`, `uCoreColor` — style from equipped stream / custom dye

Algorithm: distance-to-segment metaball field → body / glow / core masks → length gradient → refraction-like highlight → specular caustic / foam → premultiplied alpha.

### Ripples — `shaders/water_ripple.frag`

Expanding multi-ring caustic + soft foam disk at splash points (`WaterRipple` list on engine), stronger for bullseyes.

### CPU fallback

If shaders unavailable: stretched ovals along particles with stream style colors, length-gradient sheen, and tiny ricochet foam flecks on bounced droplets — kept visually close to the GPU path.

### Stream styles mapping

Painter picks edge/core colors (and optional sparkle dots) from `StreamStyle` + `customStreamColor`.

---

## Particle VFX (engine-owned, painter-drawn)

| Structure | Visual |
|-----------|--------|
| `StreamParticle` | Stream body |
| `SplashBurstParticle` | Radial sparkles on hits |
| `FloatingCallout` | Rising colored text |
| `PuddleDecal` | Floor ovals / wall streaks |
| `WaterRipple` | Expanding rings |
| Bumper pulses | Scale pop on bumper sprites |

Caps keep lists bounded (e.g. bursts ≤90, callouts ≤5, decals ≤48, ripples ≤10).

---

## Themes & Color System

### AppColors

Global UI tokens: canvas `#F3F6FA`, surface white, ink slate, accents azure/gold/mint/coral/violet, stream yellow/cyan.

### BathroomTheme → RoomThemePalette

Each theme defines wall gradients, grout, floor checker, window sky, sunbeam, bath mat, porcelain tiers, pajama colors, night flag, accent.

`chapterThemeForLevel`:

| Levels | Auto theme |
|--------|------------|
| 1–4 | Sunny Loft |
| 5–8 | Zen Spa |
| 9–12 | Pastel Arcade |
| 13+ | Moonlight |

Players can override with an unlocked theme; Auto Chapter follows the table above.

---

## Home Screen Atmosphere

Beyond gameplay painters, Home adds:

- `OMeshGradient` drifting vertices
- `WaveWidget` bottom horizon
- `flutter_tilt` / spring logo motion
- Live idle engine behind frosted gradient for “product in motion”

---

## Weather & Particles

`newton_particles` overlays on select scenes/modes for rain, ash, confetti-adjacent ambient motion — gated by `reducedMotion`.

Result overlay uses `confetti` package for celebration bursts.

---

## UI Motion Libraries in Play

| Package | Where |
|---------|-------|
| `flutter_animate` | Home / select micro-animations |
| `flutter_physics` | Spring buttons |
| `animated_flip_counter` | Coin displays |
| `liquid_progress_indicator_v2` | Bowl/tank meters |
| `smooth_page_indicator` | Chapter dots |
| `flutter_fortune_wheel` | Post-win jackpot |
| `scratcher` | Daily foil ticket |
| `showcaseview` | Optional legacy HUD tour (`startTour`; Replay tutorial uses coach marks) |
| `toastification` | Non-blocking toasts |

All respect reduced-motion where wired.

---

## Aim Visualization

- Glowing arrow from nozzle to knob; length scales with force
- Optional ballistic ghost (`computeSightStub` / saved `bestArcByLevel`)
- Sandbox sight toggle
- Drag highlights when `isDraggingAim`

---

## Fog / Heat Visuals

Foggy Mirror modifier dims or mists the target region so players lean on ripple/audio feedback — implemented as a painter overlay rather than changing collision.

---

## Performance Notes

- World is fixed resolution logic; GPU shaders only shade the letterboxed rect
- Particle counts bounded by emission rate × airtime; dead particles removed each step
- Replay stores subsampled positions (every other particle) to keep memory light
- Rigid props are few per stage (typically 1–4)

---

## Asset Inventory

```
assets/icon/app_icon.png
assets/sfx/*.wav          # UI, hits, gadgets, win/fail, chimes
shaders/liquid_stream.frag
shaders/water_ripple.frag
```

No large bitmap scene atlases — environments are vector/Canvas drawn for crisp scaling.
