# 04 — Levels, Chapters & Game Modes

Primary source: `lib/data/levels.dart` (`LevelCatalog`).

Also: Level Studio (`SPLASH2`, `lib/studio/`), Challenge-a-Friend (`SPLASHC1`), ghosts / Time Attack — see `docs/06-systems.md` and codec tests.

## Chapter Structure

48 handcrafted stages, grouped into 8 chapters of 6 (derived from `LevelCatalog` — never hard-code totals):

| Chapter | Title | Indices | Theme |
|---------|-------|---------|-------|
| 1 | Outdoors | 1–6 | Bathroom, park, pond, campfire, bottle, pier |
| 2 | Coast & Craft | 7–12 | Construction, urinal, desert bank, fountain, snow, kitchen |
| 3 | Wild & Extreme | 13–18 | Festival, moon, alley surges, royal lid, volcano, golf |
| 4 | Pro Finale | 19–24 | Pool float, hoop bank, aquarium, sub, treehouse, stadium |
| 5 | Trick & Dual | 25–30 | Pinball, waterwheel, dual targets, cat, mirror bank, seagull |
| 6 | Gadgets & Bosses | 31–36 | Portal, turbine, ice vortex, weathervane, sensor boss, carousel boss |
| 7 | Jambo Journey | 37–42 | Kenya-inspired scenes; bounce/slow-mo/tunnel/flip/switch/paddle |
| 8 | Gadget Gauntlet | 43–48 | Showcase new gadgets; stage 48 is the gadget boss finale |

Lists in code:

- `campaign` → 1–24  
- `trickPuzzles` → 25–30  
- `madScienceAndBosses` → 31–36  
- `LevelsCh78.all` → 37–48  
- `allCampaignAndPuzzles` → concatenated  
- Max stars = `allCampaignAndPuzzles.length * 3` (`LevelCatalog.maxStars`, currently 144)

Unlock progression: campaign stages (1–24) gate on `highestUnlockedLevel` (clamped 1…catalog length). Legacy trick/mad-science stages (25–36) stay open once cataloged. Chapters 7–8 unlock sequentially, so stages 37+ stay locked until 36 is cleared. Old saves load unchanged.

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

### Chapter 7 — Jambo Journey

| # | Title | Target | Notable mechanics |
|---|-------|--------|-------------------|
| 37 | Matatu Stage | Jerrycan (bottle twin) | Bounce pad bank into can mouth |
| 38 | Shamba at Dawn | Maize row (bush twin) | Slow-mo bubble arc |
| 39 | Nairobi Rooftop | Water tank (bucket twin) | Wind tunnel across the roof |
| 40 | Savannah Acacia | Acacia (bush twin) | Gravity flip strip loft |
| 41 | Jiko Kitchen | Jiko (campfire twin) | Pressure switch drops gate; steam quench |
| 42 | Mombasa Dhow | Dhow (rowboat twin) | Rotating paddle timing |

### Chapter 8 — Gadget Gauntlet

| # | Title | Mechanics |
|---|-------|-----------|
| 43 | Bounce Primer | Chain two bounce pads into fountain |
| 44 | Prism Fan | Splitter prism; fillWeight share ≤ 1.0 |
| 45 | Slow Tunnel | Slow-mo bubble into wind tunnel |
| 46 | Switch & Gate | Pressure plate opens vault gate |
| 47 | Paddle Flip | Rotating paddle + gravity flip strip |
| 48 | BOSS: Gadget Gauntlet | Pad + prism + tunnel + paddle finale |

---

## Scenes (`LevelScene`)

Environments drive backdrop art + audio room DSP. Base set:

`bathroom`, `park`, `forestPond`, `campfire`, `roadside`, `pier`, `construction`, `restroom`, `desert`, `courtyard`, `snow`, `kitchen`, `festival`, `moon`, `alley`, `palace`, `volcano`, `golfCourse`, `poolParty`, `basketballCourt`, `aquarium`, `submarine`, `treehouse`, `stadium`.

Chapter 7 adds: `matatuStage`, `shambaDawn`, `nairobiRooftop`, `savannahAcacia`, `jikoKitchen`, `mombasaHarbor`.

## Targets (`TargetKind`)

Each has a short HUD gauge label (e.g. `BOWL`, `BUSH`, `HOOP`, `THRONE`). Hit SFX can be target-specific (bush rustle, fire hiss, net swish, bottle glug…).

Chapter 7 twins reuse existing hit geometry: `jerrycan`→bottle, `maizeRow`/`acacia`→bush, `waterTank`→bucket, `jiko`→campfire, `dhow`→rowboat.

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
- Later rounds: closed lids, sliding targets, surges, and Ch.7–8 gadgets (bounce pads, wind tunnels, …)
- Boss Rush includes stage 48 (`Gadget Gauntlet` finale) in the rotation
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

Order: stages **35 → 36 → 48 → 34 → 30** repeating with bump to drain/capacity. **5** starting lives. Tracks `bossRushBest`.

### Gauntlet (`gauntlet`)

Roguelite arcade run (up to **12** rounds):

- Rounds built from `endlessLevel` with a per-run seed; every **4th** round is a boss (`35 / 36 / 48 / 34 / 30`)
- **3** lives for the whole run (no per-round reset); `Second Wind` perk can add lives
- Between rounds: pick 1 of 3 rarity-weighted **Perks**; optional **Risky Deal** accepts a Curse for a Legendary perk or double coins next clear
- Perks apply via `PerkModifiers` on a **copy** of the level + `GauntletMods` on the engine (same pattern as Heat/`ChallengeModifier`)
- End-of-run chest coins; persists `gauntletBestDepth`
- **Weekly Gauntlet**: ISO-week seed (`weeklyGauntletWeekKey` / `weeklyGauntletBestDepth`) so everyone shares the ladder that week

### Level Studio (Home → former Physics Lab)

Full authoring hub (`lib/screens/level_studio/`):

- **My Levels** — 30 local slots (name, emoji, scene thumbnail, last-edited, Verified badge); open / rename / duplicate / delete
- **Editor** — palette for gadgets (bumper, mirror, spring, splitter, slow-mo, wind, flip-G, props), scenes, targets; drag / rotate / scale with snap grid; undo/redo; object cap 24
- Live physics sliders (density / thrust / spread / draft / grogginess)
- **Test play** — infinite resources (sandbox rules)
- **Verify** — normal rules; a clear stores the winning input tape; required before Share
- **Share** — `SPLASH2:` code + QR; import also accepts classic `SPLASH1:`
- **Play shared level** — author name + Verified badge + thumbnail

Legacy `GameMode.sandbox` UI remains inside `GameScreen` for quick lab chips, but Home Lab opens Level Studio.

### Time Attack (Stage Card toggle)

Campaign stage with patience drain disabled, live timer, bronze/silver/gold pars, best time tracked. Compatible with Race my ghost.

### Challenge-a-Friend

Share `SPLASHC1:` codes after Daily/Endless/Stage/Time Attack. Home mode **Challenge** enters a code and runs the friend’s seeded stage for a local You vs Friend comparison.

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
