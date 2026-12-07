# Splash!

A clean daylight target physics arcade game built with Flutter (`com.drrank1.splash`).

## Tech Stack & Architecture
- **Rigid-Body Physics**: Powered by [`forge2d`](https://github.com/flame-engine/forge2d) (Box2D v3 native physics) for dynamic ducks, stacked cups, beach balls, and hinged seesaws alongside custom ballistic stream & bank-shot solvers.
- **GPU Shaders**: Custom GLSL fragment shaders (`shaders/liquid_stream.frag` metaball ribbon + `shaders/water_ripple.frag` impact caustics) compiled via [`flutter_shaders`](https://github.com/jonahwilliams/flutter_shaders).
- **Audio**: Low-latency C++ sound mixing & pitch-modulated stream flow audio via [`flutter_soloud`](https://github.com/alnitak/flutter_soloud).
- **Spring UI Motion**: Velocity-preserving spring buttons and playful UI motion powered by [`flutter_physics`](https://github.com/sangddn/flutter_physics).
- **Monetization**: Integrated Unity Ads (`unity_ads_plugin` — Android `6239442` / iOS `6239443`).

## Game Modes
- **Stages Campaign**: 6 progressive chapters spanning bathroom classics, parks, Trick Pinball, Dual targets, Portals, Weathervanes, Ice barriers, and Contraption Bosses.
- **Endless & Survival**: Procedural generating rounds that scale continuously.
- **Modes**: Stealth, 60s Blitz, Daily Challenge, 2P Party, Boss Rush, Trick Burst, Simultaneous 2P Duel, and **Physics Lab** with shareable `SPLASH1:` course codes.

## Google Play Assets
Store graphics, metadata, Privacy Policy (`play_store/privacy_policy.html`), and screenshots live in [play_store/](play_store/).
