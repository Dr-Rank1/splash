# 04 — Levels, Chapters & Game Modes

Primary source: `lib/data/levels.dart` (`LevelCatalog`).

## Chapter Structure

36 handcrafted stages, grouped into 6 chapters of 6:

| Chapter | Title | Indices | Theme |
|---------|-------|---------|-------|
| 1 | Outdoors | 1–6 | Bathroom, park, pond, campfire, bottle, pier |
| 2 | Coast & Craft | 7–12 | Construction, urinal, desert bank, fountain, snow, kitchen |
| 3 | Wild & Extreme | 13–18 | Festival, moon, alley surges, royal lid, volcano, golf |
| 4 | Pro Finale | 19–24 | Pool float, hoop bank, aquarium, sub, treehouse, stadium |
| 5 | Trick & Dual | 25–30 | Pinball, waterwheel, dual targets, cat, mirror bank, seagull |
| 6 | Gadgets & Bosses | 31–36 | Portal, turbine, ice vortex, weathervane, sensor boss, carousel boss |

Lists in code:

- `campaign` → 1–24  
- `trickPuzzles` → 25–30  
- `madScienceAndBosses` → 31–36  
- `allCampaignAndPuzzles` → concatenated  
- Max stars = `36 * 3 = 108` (`LevelCatalog.maxStars`)

Unlock progression: clearing stage N unlocks N+1 via `highestUnlockedLevel` (clamped 1–36).

---

## Campaign Stage Digest

### Chapter 1 — Outdoors

| # | Title | Target | Notable mechanics |
|---|-------|--------|-------------------|
| 1 | Morning Bathroom | Toilet | Tutorial calm; rubber duck prop |
| 2 | Park Hedge Bush | Bush | Crouch stance |
| 3 | Forest Duck Pond | Pond | High thrust / low density lob |
| 4 | Douse the Campfire | Campfire | Heavy gravity + steam updraft |
| 5 | Road-Trip Bottle | Bottle | Narrow mouth + fragile splash-back |
| 6 | Bobbing Rowboat | Rowboat | Balancing, headwind, bob+slide, coin ring |

### Chapter 2 — Coast & Craft

| # | Title | Target | Notable mechanics |
|---|-------|--------|-------------------|
| 7 | Job-Site Bucket | Bucket | Tiptoe + girder deflector |
| 8 | Wall Urinal Dash | Urinal | High rim + oscillating curtain |
| 9 | Desert Cactus Oasis | Oasis | Boulder + bank mirror, tailwind |
| 10 | Plaza Fountain | Fountain | Sliding target |
| 11 | Blizzard Meltdown | Snow | Wobbly + headwind + grogginess |
| 12 | Kitchen Sink Trick | Sink | Counter + mirror + bumper; stacked cups |

### Chapter 3 — Wild & Extreme

| # | Title | Target | Notable mechanics |
|---|-------|--------|-------------------|
| 13 | Festival Trough | Trough | High wobble + sliding trough |
| 14 | Moon Crater Zero-G | Crater | Floating stance, ultra-low gravity |
| 15 | Stormy Alley Drain | Drain | Physics surges every 3.5s |
| 16 | Royal Throne Hall | Golden Throne | Closed lid + curtain + bob/slide + surges |
| 17 | Volcano Hot Spring | Hot Spring | Steam + low density + draft |
| 18 | Fairway Birdie Cup | Golf Cup | Tiny target + headwind |

### Chapter 4 — Pro Finale

| # | Title | Target | Notable mechanics |
|---|-------|--------|-------------------|
| 19 | Flamingo Pool Float | Pool Float | Large slide + beach ball |
| 20 | Streetball Hoop Bank | Basketball Hoop | Elevated backboard mirror + coin ring |
| 21 | Aquarium Fishbowl | Fishbowl | Curtain timing + draft |
| 22 | Submarine Hatch | Porthole | Balancing + heavy headwind + surges |
| 23 | Canopy Treehouse | Birdbath | Floating + grogginess |
| 24 | Grand Stadium Finale | Trophy Cup | Championship mix of lid-less moving target + wind + surges |

### Chapter 5 — Trick & Dual

| # | Title | Mechanics |
|---|-------|-----------|
| 25 | Pinball Courtyard | Bumpers, coin ring, seesaw + cups |
| 26 | Waterwheel Lock | Spin wheel to open sealed golden lid |
| 27 | Twin Flower Basins | Dual fill bush + birdbath 50/50 |
| 28 | Alley Cat Patrol | Moving cat blocker + coin ring |
| 29 | Mirror Swish Studio | Forced bank off high mirror into hoop |
| 30 | Pier Seagull Finale | Seagull + buoy bumper + bobbing boat |

### Chapter 6 — Gadgets & Bosses

| # | Title | Mechanics |
|---|-------|-----------|
| 31 | Portal Vault | Blue→orange portal past vault wall |
| 32 | Turbine & Soap Bubbles | Floor air vent + poppable bubbles |
| 33 | Cryo Gravity Vortex | Gravity orb + meltable ice barrier |
| 34 | Weathervane & Sponge | Flip wind; avoid sponge soak |
| 35 | BOSS: Sensor-Lid Bot | Lid auto-closes ~3.4s; stun glowing eye |
| 36 | BOSS: Dish Carousel | Rotating gold vs soap bowls |

---

## Scenes (`LevelScene`)

24 environments drive backdrop art + audio room DSP:

`bathroom`, `park`, `forestPond`, `campfire`, `roadside`, `pier`, `construction`, `restroom`, `desert`, `courtyard`, `snow`, `kitchen`, `festival`, `moon`, `alley`, `palace`, `volcano`, `golfCourse`, `poolParty`, `basketballCourt`, `aquarium`, `submarine`, `treehouse`, `stadium`.

## Targets (`TargetKind`)

Each has a short HUD gauge label (e.g. `BOWL`, `BUSH`, `HOOP`, `THRONE`). Hit SFX can be target-specific (bush rustle, fire hiss, net swish, bottle glug…).

## Game Modes In Detail

### Campaign Single (`campaignSingle`)

- Play unlocked stages from Level Select
- Stars + best accuracy saved per index
- First clear coins: `20 + (stars-1)*5`; star improvements: `8 + newStars*5`
- Optional Heat modifiers for +30% coins
- Auto-advance setting can chain to next stage

### Classic Survival (`classicSurvival`)

- Same stage catalog as campaign, started from level 1
- Emphasizes lives across a run (same engine/lives system)

### Endless (`endless`)

`endlessLevel(streakIndex)` procedural:

- Picks random campaign base scene/target
- Scales density/thrust/spread/draft/grogginess with difficulty
- Later rounds: closed lids, sliding targets, surges
- Tracks `endlessBestScore` / `endlessBestStreak`
- Coins ≈ `12 + clamp(streak*2, 0, 12)` per clear

### Stealth (`stealth`)

- Quiet night-ninja rules via `stealthMode`
- Noise from misses; bullseyes hush
- Wake sleeper = fail
- Bonus coins if finish under ~35–40% noise (ghost achievement <40%)

### 60s Blitz (`blitz`)

- Global 60s countdown (`patienceDrainPerSec = 0`)
- Micro quotas (`targetBowlDrops = 38`)
- Each clear: +4s time, advance to new `blitzTarget`
- End awards coins from clears; stars based on clear count

### Daily Challenge (`daily`)

- Seed = `year*10000 + month*100 + day` — same for all players that day
- Built from endless-like base + bumper + coin ring
- First completion of the day: **45** coins (else 15) + streak tracking
- Day 3 / Day 7 of streak grant free Extra Time / Extra Chance

### 2P Party Pass (`partyPass`)

- Pass-and-play: P1 clears, then P2 attempts same seeded endless-style stage
- Winner by accuracy (tie-break faster time)
- +15 coins for the duel

### Split Duel (`splitDuel`)

- Simultaneous left vs right into shared center fountain
- Independent bladders/fills; first to 100% wins
- No patience drain; huge mess allowance

### Trick Burst (`burstPuzzle`)

Cycles 3 puzzle templates: Portal Shot, Mirror Bank, Vortex Curve. Charge/release instead of continuous flow.

### Boss Rush (`bossRush`)

Order: stages **35 → 36 → 34 → 30** repeating with bump to drain/capacity. **5** starting lives. Tracks `bossRushBest`.

### Physics Lab / Sandbox (`sandbox`)

- Pick any world template
- Live-edit density/thrust/spread/draft/grogginess
- Place bumpers, mirrors, rigid props
- Infinite bladder / no mess fail / no patience drain
- Export/import via `SPLASH1:` codec + QR (`LevelShareCodec`)

---

## Procedural Helpers Cheat Sheet

| API | Used by |
|-----|---------|
| `endlessLevel(i, seed?)` | Endless, Daily base, Party |
| `stealthStage(i)` | Stealth |
| `blitzTarget(i, seed?)` | Blitz |
| `dailyChallenge(date)` | Daily |
| `burstPuzzleStage(i)` | Burst |
| `bossRushStage(i)` | Boss Rush |
| `splitDuelStage()` | Split Duel |
| `forCampaignIndex(i)` | Campaign / Survival / Lab base |

## Heat Cards (Level Select)

Players can toggle any combination of `ChallengeModifier`s before campaign/endless runs. They persist in `PlayerProgress.activeModifiers`.
