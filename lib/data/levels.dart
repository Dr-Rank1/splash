import 'dart:math' as math;
import 'dart:ui';

import '../models/game_models.dart';

/// 24 handcrafted levels across 4 themed chapters—every stage features a
/// distinct scene, target object, outfit, and stance!
class LevelCatalog {
  LevelCatalog._();

  static const int maxStars = 72; // 24 levels * 3 stars

  static const List<String> chapterTitles = [
    'Ch.1 Outdoors',
    'Ch.2 Coast & Craft',
    'Ch.3 Wild & Extreme',
    'Ch.4 Pro Finale',
  ];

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
      17 => 'Volcano Rim',
      18 => 'Golf Fairway',
      19 => 'Pool Party',
      20 => 'Street Court',
      21 => 'Sunlit Gallery',
      22 => 'Submarine Deck',
      23 => 'Canopy Branch',
      24 => 'Grand Stadium',
      _ => 'World #$index',
    };
  }

  static const List<LevelConfig> campaign = [
    // Chapter 1: Outdoors & Daily Classics (1-6)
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
    LevelConfig(
      index: 2,
      title: 'Park Hedge Bush',
      subtitle: 'Crouch behind the park bench and aim cleanly into the bush!',
      scene: LevelScene.park,
      targetKind: TargetKind.bush,
      outfit: CharacterOutfit.hiker,
      stance: CharacterStance.crouching,
      physics: PhysicsParams(density: 1.12, thrust: 1.08, spread: 0.14),
      toiletX: 715.0,
      bowlRimY: 405.0,
      bowlHalfWidth: 56.0,
      patienceDrainPerSec: 4.7,
      hint: 'Low crouch stance! Lob right into the leafy green bush.',
    ),
    LevelConfig(
      index: 3,
      title: 'Forest Duck Pond',
      subtitle: 'Land your arc on the lilypad pond across the meadow.',
      scene: LevelScene.forestPond,
      targetKind: TargetKind.pond,
      outfit: CharacterOutfit.hiker,
      stance: CharacterStance.standing,
      physics: PhysicsParams(density: 0.92, thrust: 1.48, spread: 0.12),
      toiletX: 775.0,
      bowlRimY: 454.0,
      bowlHalfWidth: 74.0,
      patienceDrainPerSec: 4.9,
      hint: 'High thrust! Ease back on power to splash the pond.',
    ),
    LevelConfig(
      index: 4,
      title: 'Douse the Campfire',
      subtitle: 'Extinguish the crackling embers under the starry pines!',
      scene: LevelScene.campfire,
      targetKind: TargetKind.campfire,
      outfit: CharacterOutfit.camper,
      stance: CharacterStance.standing,
      physics: PhysicsParams(density: 1.45, thrust: 1.10, spread: 0.44),
      toiletX: 695.0,
      bowlRimY: 432.0,
      bowlHalfWidth: 52.0,
      patienceDrainPerSec: 5.1,
      hint: 'Heavy gravity & wide spray—douse the glowing logs!',
    ),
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
      patienceDrainPerSec: 5.2,
      hint: 'Tight spread, tiny target! Dial in steady pinpoint aim.',
    ),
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
      patienceDrainPerSec: 5.4,
      hint: 'Sea headwind + rocking boat! Aim slightly farther forward.',
    ),

    // Chapter 2: Coast, Craft & Tricks (7-12)
    LevelConfig(
      index: 7,
      title: 'Job-Site Bucket',
      subtitle: 'Stand tall on a crate and lob over a girder into the bucket!',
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
      patienceDrainPerSec: 5.5,
      hint: 'Elevated on a crate—lob cleanly over the steel beam!',
    ),
    LevelConfig(
      index: 8,
      title: 'Wall Urinal Dash',
      subtitle: 'High wall-mounted urinal behind a moving stall panel!',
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
      patienceDrainPerSec: 5.6,
      hint: 'Elevated wall target! Time the gap past the stall door.',
    ),
    LevelConfig(
      index: 9,
      title: 'Desert Cactus Oasis',
      subtitle: 'Bank off a canyon sandstone mirror into the desert spring!',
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
      patienceDrainPerSec: 5.7,
      hint: 'Lob over the boulder OR bank off the sunlit Mirror!',
    ),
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
      patienceDrainPerSec: 5.8,
      hint: 'Track the gliding marble fountain across the plaza!',
    ),
    LevelConfig(
      index: 11,
      title: 'Blizzard Meltdown',
      subtitle: 'Shivering in alpine snow! Hit the snow target in icy gusts.',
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
      patienceDrainPerSec: 5.9,
      hint: 'You are shivering! Counter the icy headwind & wobble.',
    ),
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
      patienceDrainPerSec: 6.0,
      hint: 'Bounce off the kitchen Mirror or clear the counter!',
    ),

    // Chapter 3: Wild & Extreme (13-18)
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
      patienceDrainPerSec: 6.1,
      hint: 'Wide trough, but both you and the cart are moving!',
    ),
    LevelConfig(
      index: 14,
      title: 'Moon Crater Zero-G',
      subtitle: 'Floating in lunar gravity! Ultra-floaty stream arcs far.',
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
      patienceDrainPerSec: 6.1,
      hint: 'Low Moon gravity & floating suit! Use gentle force.',
    ),
    LevelConfig(
      index: 15,
      title: 'Stormy Alley Drain',
      subtitle: 'Shifting alley squalls change wind & pressure every 3.5s!',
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
      patienceDrainPerSec: 6.2,
      hint: 'Watch the Conditions pill when storm gusts shift!',
    ),
    LevelConfig(
      index: 16,
      title: 'Royal Throne Hall',
      subtitle: 'Closed golden lid, royal curtains, moving dais & surges!',
      scene: LevelScene.palace,
      targetKind: TargetKind.goldenThrone,
      outfit: CharacterOutfit.king,
      stance: CharacterStance.tiptoe,
      physics: PhysicsParams(
        density: 1.24,
        thrust: 1.28,
        spread: 0.24,
        draft: -0.42,
        grogginess: 0.40,
      ),
      toiletX: 770.0,
      bowlRimY: 365.0,
      bowlHalfWidth: 46.0,
      startsWithLidClosed: true,
      toiletBobAmplitude: 16.0,
      toiletBobSpeed: 1.5,
      toiletSlideAmplitude: 36.0,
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
      patienceDrainPerSec: 6.3,
      hint: 'Lift the golden lid, clear the velvet curtain!',
    ),
    LevelConfig(
      index: 17,
      title: 'Volcano Hot Spring',
      subtitle: 'Geothermal updrafts make your stream float across basalt rocks!',
      scene: LevelScene.volcano,
      targetKind: TargetKind.hotSpring,
      outfit: CharacterOutfit.hiker,
      stance: CharacterStance.balancing,
      physics: PhysicsParams(
        density: 0.62,
        thrust: 1.16,
        spread: 0.20,
        draft: 0.45,
      ),
      toiletX: 785.0,
      bowlRimY: 440.0,
      bowlHalfWidth: 54.0,
      patienceDrainPerSec: 6.3,
      hint: 'Thermal tailwind carries far—keep a low angle!',
    ),
    LevelConfig(
      index: 18,
      title: 'Fairway Birdie Cup',
      subtitle: 'Crouch on the golf green and sink a tight sniper shot in the cup!',
      scene: LevelScene.golfCourse,
      targetKind: TargetKind.golfCup,
      outfit: CharacterOutfit.casual,
      stance: CharacterStance.crouching,
      physics: PhysicsParams(
        density: 1.08,
        thrust: 1.18,
        spread: 0.08,
        draft: -0.30,
      ),
      toiletX: 755.0,
      bowlRimY: 452.0,
      bowlHalfWidth: 36.0,
      patienceDrainPerSec: 6.4,
      hint: 'Small golf cup on the green—watch the gentle headwind!',
    ),

    // Chapter 4: Pro Championship (19-24)
    LevelConfig(
      index: 19,
      title: 'Flamingo Pool Float',
      subtitle: 'Aim into a drifting inflatable ring across the turquoise pool!',
      scene: LevelScene.poolParty,
      targetKind: TargetKind.poolFloat,
      outfit: CharacterOutfit.festival,
      stance: CharacterStance.standing,
      physics: PhysicsParams(density: 1.04, thrust: 1.22, spread: 0.16),
      toiletX: 730.0,
      bowlRimY: 446.0,
      bowlHalfWidth: 50.0,
      toiletSlideAmplitude: 75.0,
      toiletSlideSpeed: 1.45,
      patienceDrainPerSec: 6.4,
      hint: 'Track the pink floatie gliding across the pool!',
    ),
    LevelConfig(
      index: 20,
      title: 'Streetball Hoop Bank',
      subtitle: 'Bank cleanly off the elevated glass backboard into the net!',
      scene: LevelScene.basketballCourt,
      targetKind: TargetKind.basketballHoop,
      outfit: CharacterOutfit.hoodie,
      stance: CharacterStance.tiptoe,
      physics: PhysicsParams(density: 0.92, thrust: 1.38, spread: 0.10),
      toiletX: 775.0,
      bowlRimY: 285.0,
      bowlHalfWidth: 44.0,
      deflectors: [
        BounceSurface(
          start: Offset(830, 185),
          end: Offset(830, 295),
          restitution: 0.85,
          label: 'Mirror',
        ),
      ],
      patienceDrainPerSec: 6.5,
      hint: 'Swish directly from above OR bank off the backboard!',
    ),
    LevelConfig(
      index: 21,
      title: 'Aquarium Fishbowl',
      subtitle: 'Elevated glass fishbowl behind a swaying gallery curtain!',
      scene: LevelScene.aquarium,
      targetKind: TargetKind.fishbowl,
      outfit: CharacterOutfit.casual,
      stance: CharacterStance.standing,
      physics: PhysicsParams(
        density: 1.10,
        thrust: 1.26,
        spread: 0.14,
        draft: 0.35,
      ),
      toiletX: 785.0,
      bowlRimY: 345.0,
      bowlHalfWidth: 44.0,
      deflectors: [
        BounceSurface(
          start: Offset(490, 105),
          end: Offset(490, 235),
          restitution: 0.35,
          label: 'Curtain',
          oscillateY: 90.0,
          oscillateSpeed: 1.75,
        ),
      ],
      patienceDrainPerSec: 6.5,
      hint: 'Time the gallery curtain to top up the fishbowl!',
    ),
    LevelConfig(
      index: 22,
      title: 'Submarine Hatch',
      subtitle: 'Rocking steel sub deck in fierce sea squalls and surging wind!',
      scene: LevelScene.submarine,
      targetKind: TargetKind.porthole,
      outfit: CharacterOutfit.sailor,
      stance: CharacterStance.balancing,
      physics: PhysicsParams(
        density: 1.20,
        thrust: 1.32,
        spread: 0.22,
        draft: -0.60,
      ),
      toiletX: 760.0,
      bowlRimY: 425.0,
      bowlHalfWidth: 44.0,
      surgeIntervalSec: 3.8,
      patienceDrainPerSec: 6.6,
      hint: 'Rocking deck + gale-force squalls—watch the wind arrows!',
    ),
    LevelConfig(
      index: 23,
      title: 'Canopy Treehouse',
      subtitle: 'Aim high from a swaying tree branch into a distant birdbath!',
      scene: LevelScene.treehouse,
      targetKind: TargetKind.birdbath,
      outfit: CharacterOutfit.camper,
      stance: CharacterStance.floating,
      physics: PhysicsParams(
        density: 0.88,
        thrust: 1.15,
        spread: 0.22,
        grogginess: 0.55,
      ),
      toiletX: 775.0,
      bowlRimY: 375.0,
      bowlHalfWidth: 44.0,
      patienceDrainPerSec: 6.7,
      hint: 'Swaying branch shifts your launch height—stay steady!',
    ),
    LevelConfig(
      index: 24,
      title: 'Grand Stadium Finale',
      subtitle: 'Championship trophy cup, moving dais, banners, wind & surges!',
      scene: LevelScene.stadium,
      targetKind: TargetKind.trophyCup,
      outfit: CharacterOutfit.king,
      stance: CharacterStance.tiptoe,
      physics: PhysicsParams(
        density: 1.28,
        thrust: 1.34,
        spread: 0.24,
        draft: -0.50,
        grogginess: 0.45,
      ),
      toiletX: 765.0,
      bowlRimY: 360.0,
      bowlHalfWidth: 44.0,
      toiletBobAmplitude: 16.0,
      toiletBobSpeed: 1.6,
      toiletSlideAmplitude: 42.0,
      toiletSlideSpeed: 1.2,
      surgeIntervalSec: 4.0,
      deflectors: [
        BounceSurface(
          start: Offset(480, 110),
          end: Offset(480, 220),
          restitution: 0.35,
          label: 'Curtain',
          oscillateY: 75.0,
          oscillateSpeed: 1.6,
        ),
      ],
      patienceDrainPerSec: 6.8,
      hint: 'The Grand Championship—sink it cleanly to claim the trophy!',
    ),
  ];

  static LevelConfig forCampaignIndex(int index) {
    final clamped = index.clamp(1, campaign.length);
    return campaign[clamped - 1];
  }

  /// Generates wildly varied Endless rounds cycling across all 24 scenes & targets!
  static LevelConfig endlessLevel(int streakIndex, {int? seed}) {
    final rng = math.Random((seed ?? 9173) + streakIndex * 7919);
    final difficulty = (streakIndex - 1).clamp(0, 20) / 20.0;

    final pick = rng.nextInt(campaign.length);
    final base = campaign[pick];
    final outfits = CharacterOutfit.values;
    final stances = CharacterStance.values;

    final outfit = outfits[rng.nextInt(outfits.length)];
    final stance = streakIndex >= 2
        ? stances[rng.nextInt(stances.length)]
        : base.stance;

    final density = base.scene == LevelScene.moon
        ? 0.44 + rng.nextDouble() * 0.2
        : 0.72 + rng.nextDouble() * (0.8 + 0.4 * difficulty);
    final thrust = 0.88 + rng.nextDouble() * (0.52 + 0.3 * difficulty);
    final spread = 0.08 + rng.nextDouble() * (0.24 + 0.28 * difficulty);
    final draft = (rng.nextDouble() * 2.0 - 1.0) * (0.3 + 0.5 * difficulty);
    final groggy = stance == CharacterStance.wobbly
        ? 0.45 + rng.nextDouble() * 0.35
        : (streakIndex >= 4 ? rng.nextDouble() * 0.35 : 0.0);

    final toiletX = 655.0 + rng.nextDouble() * 165.0;
    final halfWidth = (50.0 - 10.0 * difficulty + (rng.nextDouble() - 0.5) * 8)
        .clamp(36.0, 58.0);
    final closedLid = (base.targetKind == TargetKind.toilet ||
            base.targetKind == TargetKind.goldenThrone) &&
        streakIndex >= 2 &&
        rng.nextDouble() < 0.45;
    final slideAmp = streakIndex >= 3 && rng.nextDouble() < 0.45
        ? 28.0 + rng.nextDouble() * 34.0
        : 0.0;
    final surge = streakIndex >= 6 && rng.nextDouble() < 0.35 ? 4.0 : 0.0;

    return LevelConfig(
      index: streakIndex,
      title: 'Endless #$streakIndex • ${worldLabelForLevel(base.index)}',
      subtitle: _describeProcedural(
        density,
        thrust,
        spread,
        draft,
        closedLid,
        slideAmp > 0,
      ),
      scene: base.scene,
      targetKind: base.targetKind,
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
      bowlRimY: base.bowlRimY,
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
    if (tags.isEmpty) return 'Wildcard round!';
    return '${tags.join(' • ')}.';
  }
}
