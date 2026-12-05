import 'dart:math' as math;
import 'dart:ui';

import '../models/game_models.dart';

/// 16 wildly distinct levels—each with its own world, target object, outfit & stance!
class LevelCatalog {
  LevelCatalog._();

  static const int maxStars = 48;

  static String worldLabelForLevel(int index) {
    return switch (index) {
      1 => 'Sunny Bathroom',
      2 => 'City Park',
      3 => 'Forest Lake',
      4 => 'Pine Camp',
      5 => 'Highway Stop',
      6 => 'Ocean Pier',
      7 => 'Job Site',
      8 => 'Subway Tile',
      9 => 'Red Desert',
      10 => 'Marble Plaza',
      11 => 'Snowy Peak',
      12 => 'Home Kitchen',
      13 => 'Music Fest',
      14 => 'Lunar Surface',
      15 => 'Rainy Alley',
      16 => 'Royal Hall',
      _ => 'World #$index',
    };
  }

  static const List<LevelConfig> campaign = [
    // 1. Classic sunny loft bathroom
    LevelConfig(
      index: 1,
      title: 'Morning Bathroom',
      subtitle: 'Bright loft, calm air. Hit the gold bullseye for 1.5x fill!',
      scene: LevelScene.bathroom,
      targetKind: TargetKind.toilet,
      outfit: CharacterOutfit.pajamas,
      stance: CharacterStance.standing,
      physics: PhysicsParams(density: 1.0, thrust: 1.0, spread: 0.08),
      toiletX: 700.0,
      patienceDrainPerSec: 4.2,
      hint: 'Drag to aim, hold FLOW, hit the gold center!',
    ),

    // 2. Sneaky Park Bush (crouching behind a park bench!)
    LevelConfig(
      index: 2,
      title: 'Park Hedge Bush',
      subtitle: 'Crouch low in the sunny park and aim cleanly into the leafy bush!',
      scene: LevelScene.park,
      targetKind: TargetKind.bush,
      outfit: CharacterOutfit.hiker,
      stance: CharacterStance.crouching,
      physics: PhysicsParams(density: 1.12, thrust: 1.08, spread: 0.14),
      toiletX: 715.0,
      bowlRimY: 405.0,
      bowlHalfWidth: 56.0,
      patienceDrainPerSec: 4.8,
      hint: 'Low crouch stance! Lob right into the rustling green bush.',
    ),

    // 3. Forest Duck Pond (wide shimmering water pool at ground level!)
    LevelConfig(
      index: 3,
      title: 'Forest Duck Pond',
      subtitle: 'Land your arc gently on the lilypad pond across the meadow.',
      scene: LevelScene.forestPond,
      targetKind: TargetKind.pond,
      outfit: CharacterOutfit.hiker,
      stance: CharacterStance.standing,
      physics: PhysicsParams(density: 0.92, thrust: 1.48, spread: 0.12),
      toiletX: 775.0,
      bowlRimY: 454.0,
      bowlHalfWidth: 74.0,
      patienceDrainPerSec: 5.0,
      hint: 'High thrust! Ease back on power so you land in the pond.',
    ),

    // 4. Campfire Douse (put out crackling logs under starry pines!)
    LevelConfig(
      index: 4,
      title: 'Douse the Campfire',
      subtitle: 'Put out the crackling embers before the forest heat spreads!',
      scene: LevelScene.campfire,
      targetKind: TargetKind.campfire,
      outfit: CharacterOutfit.camper,
      stance: CharacterStance.standing,
      physics: PhysicsParams(density: 1.45, thrust: 1.10, spread: 0.44),
      toiletX: 695.0,
      bowlRimY: 432.0,
      bowlHalfWidth: 52.0,
      patienceDrainPerSec: 5.2,
      hint: 'Heavy gravity & wide scatter—douse the glowing embers!',
    ),

    // 5. Road Trip Bottle (tiny narrow plastic bottle neck!)
    LevelConfig(
      index: 5,
      title: 'Road-Trip Bottle',
      subtitle: 'Tight highway rest stop! Thread a narrow bottle opening.',
      scene: LevelScene.roadside,
      targetKind: TargetKind.bottle,
      outfit: CharacterOutfit.hoodie,
      stance: CharacterStance.crouching,
      physics: PhysicsParams(density: 1.05, thrust: 1.02, spread: 0.05),
      toiletX: 650.0,
      bowlRimY: 410.0,
      bowlHalfWidth: 32.0,
      patienceDrainPerSec: 5.3,
      hint: 'Laser-tight spread, tiny target! Dial in pinpoint precision.',
    ),

    // 6. Windy Ocean Pier (sailor balancing on dock aiming at bobbing rowboat!)
    LevelConfig(
      index: 6,
      title: 'Bobbing Rowboat',
      subtitle: 'Balance on the dock and fight sea gusts into a drifting rowboat!',
      scene: LevelScene.pier,
      targetKind: TargetKind.rowboat,
      outfit: CharacterOutfit.sailor,
      stance: CharacterStance.balancing,
      physics: PhysicsParams(
        density: 1.0,
        thrust: 1.18,
        spread: 0.15,
        draft: -0.62,
      ),
      toiletX: 745.0,
      bowlRimY: 425.0,
      bowlHalfWidth: 54.0,
      toiletBobAmplitude: 16.0,
      toiletBobSpeed: 1.7,
      toiletSlideAmplitude: 32.0,
      toiletSlideSpeed: 1.0,
      patienceDrainPerSec: 5.5,
      hint: 'Sea headwind + rocking boat! Aim slightly farther forward.',
    ),

    // 7. Construction Bucket (tiptoeing worker on crate + steel beam!)
    LevelConfig(
      index: 7,
      title: 'Job-Site Bucket',
      subtitle: 'Stand tall on a crate and lob over a girder into the paint bucket!',
      scene: LevelScene.construction,
      targetKind: TargetKind.bucket,
      outfit: CharacterOutfit.worker,
      stance: CharacterStance.tiptoe,
      physics: PhysicsParams(density: 0.85, thrust: 1.12, spread: 0.14),
      toiletX: 775.0,
      bowlRimY: 405.0,
      bowlHalfWidth: 44.0,
      deflectors: [
        BounceSurface(
          start: Offset(470, 295),
          end: Offset(470, 470),
          restitution: 0.55,
          label: 'Girder',
        ),
      ],
      patienceDrainPerSec: 5.6,
      hint: 'You are elevated on a crate—clear the steel beam!',
    ),

    // 8. Wall Urinal & Swinging Stall Door!
    LevelConfig(
      index: 8,
      title: 'Wall Urinal Dash',
      subtitle: 'High wall-mounted urinal behind a bobbing bathroom stall door!',
      scene: LevelScene.restroom,
      targetKind: TargetKind.urinal,
      outfit: CharacterOutfit.casual,
      stance: CharacterStance.standing,
      physics: PhysicsParams(density: 0.95, thrust: 1.24, spread: 0.12),
      toiletX: 805.0,
      bowlRimY: 312.0,
      bowlHalfWidth: 42.0,
      deflectors: [
        BounceSurface(
          start: Offset(495, 115),
          end: Offset(495, 255),
          restitution: 0.35,
          label: 'Curtain',
          oscillateY: 85.0,
          oscillateSpeed: 1.6,
        ),
      ],
      patienceDrainPerSec: 5.8,
      hint: 'Elevated wall target! Time the gap as the stall panel moves.',
    ),

    // 9. Desert Oasis Bank Shot!
    LevelConfig(
      index: 9,
      title: 'Desert Cactus Oasis',
      subtitle: 'Bank off a canyon sandstone reflector into the desert spring!',
      scene: LevelScene.desert,
      targetKind: TargetKind.oasis,
      outfit: CharacterOutfit.hiker,
      stance: CharacterStance.standing,
      physics: PhysicsParams(
        density: 0.90,
        thrust: 1.25,
        spread: 0.12,
        draft: 0.32,
      ),
      toiletX: 790.0,
      bowlRimY: 420.0,
      bowlHalfWidth: 52.0,
      deflectors: [
        BounceSurface(
          start: Offset(470, 295),
          end: Offset(470, 470),
          restitution: 0.45,
          label: 'Boulder',
        ),
        BounceSurface(
          start: Offset(580, 125),
          end: Offset(745, 195),
          restitution: 0.85,
          label: 'Mirror',
        ),
      ],
      patienceDrainPerSec: 5.8,
      hint: 'Lob over the desert boulder OR bank off the sunlit Mirror!',
    ),

    // 10. Courtyard Marble Fountain (sliding stone fountain!)
    LevelConfig(
      index: 10,
      title: 'Plaza Fountain',
      subtitle: 'Tiptoe high and lead a moving marble fountain basin!',
      scene: LevelScene.courtyard,
      targetKind: TargetKind.fountain,
      outfit: CharacterOutfit.casual,
      stance: CharacterStance.tiptoe,
      physics: PhysicsParams(density: 1.12, thrust: 1.16, spread: 0.16),
      toiletX: 735.0,
      bowlRimY: 365.0,
      bowlHalfWidth: 52.0,
      toiletSlideAmplitude: 65.0,
      toiletSlideSpeed: 1.25,
      patienceDrainPerSec: 6.0,
      hint: 'Track the gliding marble fountain across the plaza!',
    ),

    // 11. Snowy Mountain Peak (shivering camper + falling snow + ice wind!)
    LevelConfig(
      index: 11,
      title: 'Blizzard Meltdown',
      subtitle: 'Shivering in alpine snow! Aim into the snow target in icy gusts.',
      scene: LevelScene.snow,
      targetKind: TargetKind.snowPile,
      outfit: CharacterOutfit.camper,
      stance: CharacterStance.wobbly,
      physics: PhysicsParams(
        density: 1.24,
        thrust: 1.22,
        spread: 0.25,
        draft: -0.45,
        grogginess: 0.55,
      ),
      toiletX: 730.0,
      bowlRimY: 428.0,
      bowlHalfWidth: 48.0,
      patienceDrainPerSec: 6.1,
      hint: 'You are shivering! Counter the icy headwind & wobble.',
    ),

    // 12. Kitchen Sink Pinball (chef tiptoeing over pot rack bumpers!)
    LevelConfig(
      index: 12,
      title: 'Kitchen Sink Trick',
      subtitle: 'Bank past hanging pans into the stainless kitchen sink!',
      scene: LevelScene.kitchen,
      targetKind: TargetKind.sink,
      outfit: CharacterOutfit.chef,
      stance: CharacterStance.tiptoe,
      physics: PhysicsParams(density: 0.96, thrust: 1.28, spread: 0.12),
      toiletX: 795.0,
      bowlRimY: 355.0,
      bowlHalfWidth: 48.0,
      deflectors: [
        BounceSurface(
          start: Offset(460, 325),
          end: Offset(460, 470),
          restitution: 0.4,
          label: 'Counter',
        ),
        BounceSurface(
          start: Offset(540, 115),
          end: Offset(695, 180),
          restitution: 0.85,
          label: 'Mirror',
        ),
        BounceSurface(
          start: Offset(350, 185),
          end: Offset(425, 145),
          restitution: 0.88,
          label: 'Bumper',
        ),
      ],
      patienceDrainPerSec: 6.2,
      hint: 'Bounce off the kitchen Mirror or clear the counter!',
    ),

    // 13. Music Festival Trough (dizzy festival fan + sliding trough!)
    LevelConfig(
      index: 13,
      title: 'Festival Trough',
      subtitle: 'Dizzy crowd energy + rolling trough cart—stay on target!',
      scene: LevelScene.festival,
      targetKind: TargetKind.trough,
      outfit: CharacterOutfit.festival,
      stance: CharacterStance.wobbly,
      physics: PhysicsParams(
        density: 1.15,
        thrust: 1.14,
        spread: 0.24,
        grogginess: 0.65,
      ),
      toiletX: 740.0,
      bowlRimY: 392.0,
      bowlHalfWidth: 58.0,
      toiletSlideAmplitude: 54.0,
      toiletSlideSpeed: 1.35,
      patienceDrainPerSec: 6.2,
      hint: 'Wide festival trough, but both you and the cart are moving!',
    ),

    // 14. Moon Crater (FLOATING Astronaut + Ultra-Low Lunar Gravity!)
    LevelConfig(
      index: 14,
      title: 'Moon Crater Zero-G',
      subtitle: 'Floating in lunar gravity! Ultra-floaty stream arcs wildly far.',
      scene: LevelScene.moon,
      targetKind: TargetKind.crater,
      outfit: CharacterOutfit.astronaut,
      stance: CharacterStance.floating,
      physics: PhysicsParams(
        density: 0.42,
        thrust: 0.82,
        spread: 0.14,
        draft: 0.15,
      ),
      toiletX: 810.0,
      bowlRimY: 438.0,
      bowlHalfWidth: 56.0,
      patienceDrainPerSec: 6.3,
      hint: 'Low Moon gravity & floating suit! Use gentle force and flat aim.',
    ),

    // 15. Rainy Storm Drain (shifting gusts every 3.5s + falling rain!)
    LevelConfig(
      index: 15,
      title: 'Stormy Alley Drain',
      subtitle: 'Shifting alley squalls change wind & pressure every 3.5 seconds!',
      scene: LevelScene.alley,
      targetKind: TargetKind.drain,
      outfit: CharacterOutfit.hoodie,
      stance: CharacterStance.balancing,
      physics: PhysicsParams(
        density: 1.18,
        thrust: 1.24,
        spread: 0.20,
        draft: -0.45,
      ),
      toiletX: 760.0,
      bowlRimY: 454.0,
      bowlHalfWidth: 52.0,
      surgeIntervalSec: 3.5,
      patienceDrainPerSec: 6.5,
      hint: 'Watch the top-left Conditions panel when storm gusts shift!',
    ),

    // 16. Royal Palace Golden Throne Finale!
    LevelConfig(
      index: 16,
      title: 'Royal Throne Finale',
      subtitle: 'Closed golden lid, royal curtains, moving dais, and pressure surges!',
      scene: LevelScene.palace,
      targetKind: TargetKind.goldenThrone,
      outfit: CharacterOutfit.king,
      stance: CharacterStance.tiptoe,
      physics: PhysicsParams(
        density: 1.26,
        thrust: 1.30,
        spread: 0.26,
        draft: -0.48,
        grogginess: 0.45,
      ),
      toiletX: 770.0,
      bowlRimY: 365.0,
      bowlHalfWidth: 44.0,
      startsWithLidClosed: true,
      toiletBobAmplitude: 18.0,
      toiletBobSpeed: 1.6,
      toiletSlideAmplitude: 38.0,
      toiletSlideSpeed: 1.15,
      surgeIntervalSec: 4.0,
      deflectors: [
        BounceSurface(
          start: Offset(485, 115),
          end: Offset(485, 225),
          restitution: 0.35,
          label: 'Curtain',
          oscillateY: 70.0,
          oscillateSpeed: 1.5,
        ),
      ],
      patienceDrainPerSec: 6.6,
      hint: 'Lift the golden lid, clear the velvet curtain, claim the crown!',
    ),
  ];

  static LevelConfig forCampaignIndex(int index) {
    final clamped = index.clamp(1, campaign.length);
    return campaign[clamped - 1];
  }

  /// Generates wildly varied Endless rounds cycling across all scenes/targets/outfits!
  static LevelConfig endlessLevel(int streakIndex, {int? seed}) {
    final rng = math.Random((seed ?? 9173) + streakIndex * 7919);
    final difficulty = (streakIndex - 1).clamp(0, 20) / 20.0;

    final scenes = LevelScene.values;
    final targets = TargetKind.values;
    final outfits = CharacterOutfit.values;
    final stances = CharacterStance.values;

    final pick = rng.nextInt(scenes.length);
    final scene = scenes[pick];
    final target = targets[pick % targets.length];
    final outfit = outfits[rng.nextInt(outfits.length)];
    final stance = streakIndex >= 2
        ? stances[rng.nextInt(stances.length)]
        : CharacterStance.standing;

    final density = scene == LevelScene.moon
        ? 0.45 + rng.nextDouble() * 0.2
        : 0.72 + rng.nextDouble() * (0.8 + 0.4 * difficulty);
    final thrust = 0.85 + rng.nextDouble() * (0.55 + 0.3 * difficulty);
    final spread = 0.08 + rng.nextDouble() * (0.24 + 0.3 * difficulty);
    final draft = (rng.nextDouble() * 2.0 - 1.0) * (0.3 + 0.5 * difficulty);
    final groggy = stance == CharacterStance.wobbly
        ? 0.45 + rng.nextDouble() * 0.35
        : (streakIndex >= 4 ? rng.nextDouble() * 0.35 : 0.0);

    final toiletX = 650.0 + rng.nextDouble() * 175.0;
    final rimY = switch (target) {
      TargetKind.pond || TargetKind.drain => 452.0,
      TargetKind.campfire || TargetKind.snowPile || TargetKind.crater => 430.0,
      TargetKind.urinal => 315.0,
      TargetKind.sink => 355.0,
      _ => 382.0 + (rng.nextDouble() - 0.5) * 30.0,
    };
    final halfWidth = (50.0 - 11.0 * difficulty + (rng.nextDouble() - 0.5) * 8)
        .clamp(34.0, 58.0);
    final closedLid = (target == TargetKind.toilet || target == TargetKind.goldenThrone) &&
        streakIndex >= 2 &&
        rng.nextDouble() < 0.45;
    final slideAmp = streakIndex >= 3 && rng.nextDouble() < 0.45
        ? 28.0 + rng.nextDouble() * 34.0
        : 0.0;
    final surge = streakIndex >= 6 && rng.nextDouble() < 0.35 ? 4.0 : 0.0;

    return LevelConfig(
      index: streakIndex,
      title: 'Endless #$streakIndex • ${worldLabelForLevel(pick + 1)}',
      subtitle: _describeProcedural(
        density,
        thrust,
        spread,
        draft,
        closedLid,
        slideAmp > 0,
      ),
      scene: scene,
      targetKind: target,
      outfit: outfit,
      stance: stance,
      physics: PhysicsParams(
        density: double.parse(density.toStringAsFixed(2)),
        thrust: double.parse(thrust.toStringAsFixed(2)),
        spread: double.parse(spread.toStringAsFixed(2)),
        draft: double.parse(draft.toStringAsFixed(2)),
        grogginess: double.parse(groggy.toStringAsFixed(2)),
      ),
      toiletX: toiletX,
      bowlRimY: rimY,
      bowlHalfWidth: halfWidth,
      startsWithLidClosed: closedLid,
      toiletSlideAmplitude: slideAmp,
      surgeIntervalSec: surge,
      patienceDrainPerSec: 5.2 + 1.6 * difficulty,
    );
  }

  static String _describeProcedural(
    double density,
    double thrust,
    double spread,
    double draft,
    bool closedLid,
    bool sliding,
  ) {
    final tags = <String>[];
    if (closedLid) tags.add('Closed Lid');
    if (sliding) tags.add('Moving Target');
    if (density > 1.4) tags.add('Heavy Drop');
    if (density < 0.7) tags.add('Low Gravity');
    if (thrust > 1.35) tags.add('High Pressure');
    if (spread > 0.42) tags.add('Wide Scatter');
    if (draft.abs() > 0.4) {
      tags.add(draft < 0 ? 'Headwind' : 'Tailwind');
    }
    if (tags.isEmpty) return 'Wildcard environment!';
    return '${tags.join(' • ')}.';
  }
}
