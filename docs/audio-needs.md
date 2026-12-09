# Audio asset pack — Splash!

No music/ambience files ship in the repo yet. `MusicService` and `SoundService`
load the paths below and **skip missing files silently**, so the game runs clean
with an empty pack.

Target loudness: **music −16 LUFS**, **ambience −20 LUFS**, peak ≤ −1 dBTP.  
Format: **Ogg Vorbis**, mono or stereo, **96–128 kbps** (prefer mono for ambience
to keep the APK small). Sample rate **44.1 kHz**. Loop points should be seamless
(zero-crossing edit); put metadata loop tags if your exporter supports them.

---

## Music (`assets/music/*.ogg`)

| File | Length | Loop | Style brief |
|------|--------|------|-------------|
| `menu_loop.ogg` | 45–70 s | full loop | Bright daylight arcade bed; playful bass + soft percussion; no vocals. |
| `chapter_0.ogg` | 50–80 s | full loop | Ch.1 Outdoors — acoustic guitar plucks, birds-adjacent warmth, light kick. |
| `chapter_1.ogg` | 50–80 s | full loop | Ch.2 Coast & Craft — coastal shuffle, woodblock + muted brass stabs. |
| `chapter_2.ogg` | 50–80 s | full loop | Ch.3 Wild & Extreme — faster drums, minor lift, adventure synth lead. |
| `chapter_3.ogg` | 50–80 s | full loop | Ch.4 Pro Finale — confident groove, clean brass, stadium-lite energy. |
| `chapter_4.ogg` | 50–80 s | full loop | Ch.5 Trick & Dual — syncopated, puzzle-y xylophone + tight drums. |
| `chapter_5.ogg` | 50–80 s | full loop | Ch.6 Gadgets & Bosses — techy pulse, metallic hits, rising tension. |
| `boss_loop.ogg` | 40–60 s | full loop | Heavier drums, low brass hits, urgency without horror. |
| `intensity_layer.ogg` | 20–40 s | full loop | Sparse hi-hat + filtered riser bed; designed to sit under chapter/boss loops at combo ≥10 or timer &lt;10 s. Keep very dry. |
| `win_stinger.ogg` | 1.2–2.0 s | oneshot | Satisfying flush chord + soft sparkle; ducks music. |
| `fail_stinger.ogg` | 0.8–1.4 s | oneshot | Soft buzz/wah — disappointing, never harsh or scary. |

Optional SFX (already listed in `SoundService` preload; skip if absent):

| File | Length | Notes |
|------|--------|-------|
| `assets/sfx/combo_break_tsk.wav` | 0.15–0.35 s | Soft tongue-click / “tsk”; falls back to pitched `quiet_shh` if missing. |

---

## Ambience (`assets/ambience/*.ogg`)

Very low in the mix (~−20 LUFS, then ducked further while the stream loop plays).
Prefer **seamless loops**, mono, 64–96 kbps.

| File | Length | Loop | Style brief |
|------|--------|------|-------------|
| `bathroom.ogg` | 20–40 s | yes | Soft room tone, distant fan, faint tile drip. |
| `park.ogg` | 25–45 s | yes | Distant birds, light breeze, kids far away. |
| `forestPond.ogg` | 25–45 s | yes | Crickets-adjacent night-soft insects + gentle water lap. |
| `campfire.ogg` | 20–40 s | yes | Low crackle + night insects; no loud pops. |
| `roadside.ogg` | 20–40 s | yes | Occasional distant cars, wind on grass. |
| `pier.ogg` | 25–45 s | yes | Soft waves, gulls far, wood creak. |
| `construction.ogg` | 20–40 s | yes | Distant clanks muted, urban bed — keep soft. |
| `restroom.ogg` | 20–40 s | yes | Fluorescent hum, muffled hallway. |
| `desert.ogg` | 25–45 s | yes | Dry wind, sparse sand hiss. |
| `courtyard.ogg` | 20–40 s | yes | Soft fountain + open-air hush. |
| `snow.ogg` | 20–40 s | yes | Cold wind, muffled quiet. |
| `kitchen.ogg` | 20–40 s | yes | Soft fridge hum, distant utensils. |
| `festival.ogg` | 25–45 s | yes | Far crowd murmur + soft music bleed (no distinct melody). |
| `moon.ogg` | 25–45 s | yes | Sparse sci-fi room tone, soft whoosh. |
| `alley.ogg` | 20–40 s | yes | Night city hush, distant AC. |
| `palace.ogg` | 25–45 s | yes | Grand hall reverb bed, quiet. |
| `volcano.ogg` | 20–40 s | yes | Low rumble + heat shimmer hiss. |
| `golfCourse.ogg` | 25–45 s | yes | Birds + soft breeze over grass. |
| `poolParty.ogg` | 25–45 s | yes | Soft water + distant chatter. |
| `basketballCourt.ogg` | 20–40 s | yes | Soft gym echo, far bounce. |
| `aquarium.ogg` | 25–45 s | yes | Bubbles + muffled underwater room. |
| `submarine.ogg` | 25–45 s | yes | Hull creak + soft sonar-adjacent drone (gentle). |
| `treehouse.ogg` | 25–45 s | yes | Leaves + wood creak + birds. |
| `stadium.ogg` | 25–45 s | yes | Soft crowd bed, no cheers spikes. |

---

## Implementation notes

- Crossfades ~0.55 s between music beds (`MusicService`).
- Intensity layer fades in at **combo ≥ 10** or **blitz timer &lt; 10 s**.
- Music ducks under win/fail stingers; ambience ducks while stream SFX loops.
- Volumes: Master × (Music | SFX | Ambience) from Settings sliders.
- Pause music/ambience on app background via lifecycle observers.
