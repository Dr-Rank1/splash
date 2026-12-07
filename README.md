# Splash!

A clean daylight target physics arcade game built with Flutter (`com.drrank1.splash`).

## Tech Stack & Open-Source Integrations
- **Rigid-Body Physics**: [`forge2d`](https://github.com/flame-engine/forge2d) (Box2D v3 native physics) for knockable rubber ducks, stacked cups, beach balls, and spring-hinged seesaws alongside custom ballistic & mirror solvers.
- **GPU Shaders**: Custom GLSL fragment shaders (`shaders/liquid_stream.frag` metaball ribbon + `shaders/water_ripple.frag` impact caustics) via [`flutter_shaders`](https://github.com/jonahwilliams/flutter_shaders).
- **Procedural Turbulence**: Continuous Perlin fractal noise wind gusts & sway via [`fast_noise`](https://github.com/bluefireteam/fast_noise).
- **Audio & Haptics**: Low-latency C++ sound mixing, pitch-reactive flow audio, Freeverb room reverb, Echo canyon/space DSP & underwater Biquad low-pass DSP via [`flutter_soloud`](https://github.com/alnitak/flutter_soloud), paired with hardware waveform patterns via [`vibration`](https://github.com/benjamindean/flutter_vibration).
- **Controls, Analytics & Retention**: Hardware Bluetooth/USB controller input via [`gamepads`](https://github.com/flame-engine/gamepads), precision analog stick aim toggle via [`flutter_joystick`](https://github.com/pavelzaichyk/flutter_joystick), custom shader stream dye via [`flex_color_picker`](https://github.com/rydmike/flex_color_picker), post-victory jackpot wheel via [`flutter_fortune_wheel`](https://github.com/kevlatus/flutter_fortune_wheel), interactive daily bonus foil card via [`scratcher`](https://github.com/slightfoot/scratcher), chapter accuracy charts via [`fl_chart`](https://github.com/imaNNeo/fl_chart), and optional live HUD tour via [`showcaseview`](https://github.com/SimformSolutionsPvtLtd/showcaseview).
- **Spring Motion, 3D Cards & VFX**: Spring buttons/UI via [`flutter_physics`](https://github.com/sangddn/flutter_physics), 3D tilt parallax cards via [`flutter_tilt`](https://github.com/iota9star/flutter_tilt), animated mesh backdrops via [`mesh`](https://github.com/renancaraujo/omesh), animated bottom wave horizon via [`wave`](https://github.com/glorylab/wave), sloshing fill HUD via [`liquid_progress_indicator_v2`](https://github.com/PetitPrinc3/liquid_progress_indicator_v2), expanding chapter dots via [`smooth_page_indicator`](https://github.com/Milad-Akarie/smooth_page_indicator), non-blocking toast alerts via [`toastification`](https://github.com/payam-zahedi/toastification), animated rolling digits via [`animated_flip_counter`](https://github.com/h65wang/flutter-animated-counter), and weather particles via [`newton_particles`](https://github.com/tguerin/newton).
- **QR Level Sharing & Wakelock**: Real scannable QR exports via [`pretty_qr_code`](https://github.com/promops/flutter_pretty_qr), cross-platform sharing via [`share_plus`](https://github.com/fluttercommunity/plus_plugins), and active screen wakelock via [`wakelock_plus`](https://github.com/fluttercommunity/wakelock_plus).
- **Monetization**: Integrated Unity Ads (`unity_ads_plugin` — Android `6239442` / iOS `6239443`).

## Game Modes
- **Stages**: 6 progressive chapters spanning bathroom classics, parks, Trick Pinball, Dual targets, Portals, Weathervanes, Ice barriers, and Contraption Bosses.
- **Endless & Survival**: Procedural generating rounds that scale continuously.
- **Arcade Modes**: Stealth, 60s Blitz, Daily Challenge, 2P Party, Boss Rush, Trick Burst, Simultaneous 2P Duel, and **Physics Lab** with shareable `SPLASH1:` course QR codes.

## Google Play Assets
Store graphics, metadata, Privacy Policy (`play_store/privacy_policy.html`), and screenshots live in [play_store/](play_store/).
