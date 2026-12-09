# 03 — Game Logic & Physics Engine

Primary source: `lib/engine/physics_engine.dart` (+ `rigid_prop_world.dart`).

## Determinism & RNG

Constructor accepts `randomSeed` and/or injectable `Random? rng`. Default seed remains `level.index * 997 + 13`. Perlin sway/wind seeds follow `randomSeed` the same way. Gameplay regression fingerprints live in `test/engine_regression_test.dart`.

Droplets are pooled (`StreamParticle.reset`) and compacted in place; gadget checks keep the documented order with empty-list / bbox early-outs only.

## Simulation Philosophy

The stream is **not** a continuous fluid solver. It is a **particle ballistic simulation**:

- Discrete `StreamParticle`s with position/velocity
- Gravity, wind, localized forces
- Segment/circle collisions with restitution
- Hit classification against target geometry
- Visual side-effects (bursts, ripples, callouts, puddle decals)

A separate **forge2d** world optionally simulates knockable props; droplets bounce off props and can knock them for bonus coins.

## Time Integration

`step(dt)`:

1. Clamp `dt` to ≤ 0.05s.
2. If already won → advance flush animation + VFX only.
3. If failed → VFX only.
4. Otherwise substep at ≤ **1/120 s** calling `_stepSingle`.
5. Step `propWorld` once per outer frame.

## Player Control State

| Field | Range / meaning |
|-------|-----------------|
| `aimAngleDeg` | −18 … 74 (base aim) |
| `aimForce` | 0.18 … 1.00 |
| `flowPressure` | 0.45 soft … 1.30 turbo |
| `isFlowing` | Continuous emission when true (non-burst modes) |
| `lidOpen` | Target aperture open/closed |
| `steadyBoostActive` | Supply reduced spread/grogginess |

### Effective aim

```
effectiveAngleDeg = aimAngleDeg
  + grogginess * 12.5 * PerlinTremor
  + balancingStanceSway (±4.5°, or ±2° with Steady Aim)
```

Nozzle origin derives from character hip pivot (stance-dependent foot position + crouch vs standing leg length) offset along a reduced angle.

### Muzzle speed

```
pressureMult = 0.72 + 0.28 * flowPressure
muzzleSpeed  = (285 + aimForce * 575) * thrust * pressureMult
```

### Gravity & wind

```
gravity    = 560 * density * (heavyGravity ? 1.38 : 1.0)
windAccelX = (±)draft * 340 * (monsoon ? 2 : 1) * PerlinGust
```

Wind sign flips when weathervane sets `draftInverted` (temporary, ~4.2s).

## Touch Aim Solver

`solveAimForWorldPoint(Offset)` runs a **3-pass analytic ballistic solve** with wind compensation so “tap anywhere” sets a plausible angle/force to land near the point. Used when `touchAnywhereAim` is enabled.

## Emission

When flowing (and not burst mode):

- Emit rate ≈ `44 * (0.72 + 0.28 * pressure)` droplets/sec
- Each droplet costs bladder: `1 / (targetBowlDrops * bladderCapacity)`
- Spread adds Gaussian angle jitter (`spread * 12.5°`) and speed jitter
- Particles tagged with `emissionId` / `seq` for ribbon shading continuity

### Burst mode

Hold FLOW charges `burstCharge` 0→1. Release fires 10–24 tight-spread droplets scaled by charge (`fireChargedBurst`).

### Split duel P2

P2 emits from right-side nozzle (`p2NozzleOrigin` near x≈848) when `p2Flowing`, depleting `p2Bladder`. Hits credit `p1DuelFill` / `p2DuelFill` separately.

## Resource Meters

### Focus / Patience

- Drains at `patienceDrainPerSec / 100` per second while **not** streaming
- Regenerates slowly while streaming (+0.018/s)
- Hits 0 → `FailReason.patienceOut`
- Some modes set drain to 0 (Blitz global clock, Split Duel, Sandbox)

### Tank / Bladder

- Starts at 1.0; depletes per emitted drop
- Empty + no live particles → `bladderEmpty`
- Supplies can refill mid-round

### Mess

- Floor/wall/tank spills increment `messHits`
- Ratio = `messHits / maxMessDrops`
- Overflow → `messOverflow`
- Resets combo streak

### Stealth noise

Only in `stealthMode`. Rim hits, floor spills, bumpers, blockers add noise. Bullseyes slightly reduce noise. At 1.0 → `wokeSleeper`.

## Target Hits

Primary target check (lid must be open):

1. Droplet crossing downward through rim band within horizontal half-width (± splash penalties for fragile bottles at high pressure).
2. Distance from center ≤ halfWidth − margin → **bowl hit**.
3. If distance ≤ `halfWidth * 0.44` → **bullseye**:
   - `bowlProgress += 1.5`
   - combo++, bonus points, gold splash/ripple
4. Else normal hit: `bowlProgress += 1.0`
5. If bounced earlier (`p.bounced`) → counts as banked hit (+points)
6. Outside soft width (except pond/bush) → **rim clink**: reverse vy, shove sideways, break combo

### Dual targets

Secondary rim checked similarly into `secondaryBowlProgress`. Win requires **both** sides to reach half of `targetBowlDrops` each (`_primaryQuota`).

### Closed lid

If lid closed and droplet crosses lid band → bounce with scatter; `closedLidHits++` (hurts Gentleman achievement).

### Carousel boss

Only `carouselActiveSlot == 0` accepts fill; other slots are soap decoys (visual pop, no progress).

### Win check

```
single: bowlProgress >= targetBowlDrops
dual:   primary & secondary each >= targetBowlDrops * 0.5
```

Sets `isWon`, stops flow, emits `levelWon`.

## Collision Gadgets (per droplet / frame)

Processed roughly in this order inside the particle loop:

1. Steam updraft force near campfire/volcano/jiko targets
2. **Gravity flip strips** — reverse local gravity inside a rect (before integrate)
3. Global wind + gravity integrate velocity
4. **Air vents** — radial force fields
5. **Wind tunnels** — strong directional force inside a box (unlike radial vents)
6. **Gravity orbs** — inverse-distance pull (slingshot)
7. **Slow-mo bubble zones** — position step ×`velocityScale` (default 0.45) while inside
8. **Portals** — teleport to exit with redirected velocity (once per particle)
9. **Ice blocks** — absorb droplet, reduce HP; shatter at 0
10. **Soap bubbles** — pop for coins
11. **Wind vane** — flip draft, kill droplet
12. **Sponge pad** — absorb until capacity, then drip
13. **Sensor boss eye** — every 5 hits stun lid open
14. **Coin rings** — one-shot coin pickup
15. **Rigid props** — forge2d impulse + bounce; knock reward +2 coins
16. **Bumpers** — circular pinball bounce + points
17. **Bounce pads** — circular reflect with energy multiplier (default ×1.15), squash pulse, bumper SFX
18. **Splitter prisms** — kill droplet, spawn 3 children at ±`spreadDeg` (default 12°); each child `fillWeight = parent/3` so credited progress per source ≤ 1.0
19. **Pressure switches** — absorb hits on the plate; at `requiredDrops` open/lower linked gate (or lid); optional `resetSec`
20. **Waterwheel** — spin; after `requiredDrops` opens lid
21. **Moving blocker** (cat/seagull) — deflect + callout
22. **Deflector segments** (girders, mirrors, curtains) + closed pressure-switch gates — segment collision
23. **Rotating paddles** — pivoting segment deflectors (`pivot`, `length`, `angularSpeed`)
24. Toilet tank body mess zone
25. Lid / primary / secondary target logic (bowl fill uses `fillWeight`)
26. Walls / ceiling / floor mess

## Character Stances

`characterFootPosition` / hip height change launch point:

| Stance | Behavior |
|--------|----------|
| standing | Default foot on floor |
| crouching | Shorter legs (54 vs 88) |
| tiptoe | Foot elevated −38 Y |
| balancing | Sinusoidal X/Y sway + aim sway |
| wobbly | Small jitter sway |
| floating | Large vertical bob (moon/treehouse) |

## Moving Targets

- `toiletSlideAmplitude/Speed` — horizontal sinusoidal target X
- `toiletBobAmplitude/Speed` — vertical rim bob
- Deflectors can `oscillateX/Y` independently
- Soap bubbles drift on sine orbits via `currentBubbleCenter`

## Physics Surges

When `surgeIntervalSec > 0` (or monsoon modifier forces ~4s):

`_triggerPhysicsSurge` randomizes density/thrust/spread/draft around base values and fires `physicsShifted` (banner + shake + SFX).

## Heat Challenge Modifiers

`ChallengeModifier` applied only in campaign/endless:

| ID | Effect |
|----|--------|
| Foggy Mirror | Visual fog (UI/painter); still playable via ripples |
| Micro Target | Half-width × 0.7 (min 24) |
| Monsoon | Wind ×2 + forced surges |
| Heavy Gravity | Gravity ×1.38 |

Active modifiers grant **+30% coins** on win.

## Supplies (in-round)

`applySupplyBoost(SupplyKind)`:

| Kind | Effect |
|------|--------|
| Extra Time | +40% patience |
| Reserve Tank | +30% bladder |
| Steady Aim | Halve spread & cut grogginess (once/round) |
| Extra Chance | Not applied in engine — GameScreen restores a life |

## Rigid Prop World (`RigidPropWorld`)

forge2d world scale: **100 px = 1 m**.

Prop kinds:

| Kind | Body |
|------|------|
| rubberDuck | Circle dynamic |
| cup | Box dynamic (stackable) |
| beachBall | Large soft circle |
| seesaw | Plank + revolute spring joint with angle limits |

`applyStreamHit` returns contact normal; engine reflects droplet velocity ×0.52. First meaningful knock awards coins/callout.

## Replay & Ghost Arc

- Every ~0.06s while playing, append a compact `ReplayFrame` (angle, force, subsampled particle positions, fills); keep last 52.
- First good shot captures `bestShotArc` via short `computeSightStub` for ghost overlay / persistence.
- `computeSightStub` integrates analytic ballistic path for trajectory hints.

## Input tapes & race ghosts

- `InputRecorder` (`lib/ghost/input_tape.dart`) captures quantized aim (0.5° / 0.01 force), flow, lid, and supply events during an attempt.
- Best won tape per stage is stored Base64url in `PlayerProgress.ghostTapesByLevel` (≤2 KB each, ~40 KB total, oldest-first eviction).
- **Race my ghost** (Stage Card) spins a second headless `PhysicsEngine` + `GhostDriver` that re-simulates the tape; `BathroomPainter` draws a translucent stream + outline character when `Fx.raceGhost` allows (Medium/High).
- Violet best-shot arc (`Fx.ghostArc`) remains High-only.

## Time Attack

- Stage Card toggle: level runs with `patienceDrainPerSec: 0`, HUD shows a live stopwatch.
- Par medals from the 3★ time gate: gold ≤18s, silver ≤22.5s, bronze ≤28s (`TimeAttackPar`).
- Persists `bestTimeByLevel` and `timeAttackMedalByLevel` (0–3).

## Events Emitted

`EngineEvent` values drive audio/haptics/UI:

`splashIn`, `bullseyeHit`, `rimClink`, `floorSplat`, `lidFlipped`, `physicsShifted`, `levelWon`, `attemptFailed`, `bumperHit`, `coinPickup`, `wheelSpun`, `stealthQuiet`, `sleeperWoke`, `blockerHit`, `portalWarp`, `iceCrack`, `bubblePop`, `sensorZap`, `spongeSquish`, `fanWhoosh`, `mopSwipe`, `quipRelief`, `quipWoah`.

## Result Object

`LevelResult` packages stars, accuracy, mess%, time, score, combo, bullseye ratio, coins (base from rings/knocks; GameScreen adds mode bonuses), hit breakdowns, achievements unlocked, replay frames, optional party summary.

## Lives & Continues (`GameScreen`)

- Default **3** hearts; Boss Rush starts with **5**.
- Fail → `lostAttempt`, decrement lives; at 0 → `gameOver`.
- Extra Chance supply / rewarded ads can restore a continue in the result overlay flow.
