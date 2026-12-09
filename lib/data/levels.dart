import 'dart:math' as math;
import 'dart:ui';

import '../models/game_models.dart';
import 'levels_ch78.dart';

/// Handcrafted stage catalog spanning themed chapters plus procedural endless
/// stages, bosses, trick puzzles, and physics props.
class LevelCatalog {
  LevelCatalog._();

  static int get maxStars => allCampaignAndPuzzles.length * 3;

  static int get chapterCount => chapterTitles.length;

  /// Stages shown per chapter page (derived — never hard-code).
  static int get stagesPerChapter {
    final total = allCampaignAndPuzzles.length;
    final chapters = chapterCount;
    if (chapters <= 0) return total;
    return (total / chapters).ceil();
  }

  /// Max stars available inside one chapter.
  static int maxStarsForChapter(int chapterIndex) =>
      levelsForChapter(chapterIndex).length * 3;

  static int chapterIndexForLevel(int levelIndex) {
    final per = stagesPerChapter;
    if (per <= 0) return 0;
    return ((levelIndex - 1) ~/ per).clamp(0, chapterCount - 1);
  }

  static List<LevelConfig> levelsForChapter(int chapterIndex) {
    final all = allCampaignAndPuzzles;
    final per = stagesPerChapter;
    final start = chapterIndex * per;
    if (start >= all.length) return const [];
    final end = (start + per).clamp(0, all.length);
    return all.sublist(start, end);
  }

  /// Unlock rule: campaign (1–24) gates on [highestUnlockedLevel].
  /// Legacy trick/mad-science stages (25–36) stay open once cataloged.
  /// Chapters 7+ unlock sequentially so new stages stay locked until 36 is cleared.
  static bool isStageUnlocked(int levelIndex, int highestUnlockedLevel) {
    const legacyOpenCeiling = 36;
    if (levelIndex > campaign.length && levelIndex <= legacyOpenCeiling) {
      return true;
    }
    return levelIndex <= highestUnlockedLevel;
  }

  static const List<String> chapterTitles = [
    'Ch.1 Outdoors',
    'Ch.2 Coast & Craft',
    'Ch.3 Wild & Extreme',
    'Ch.4 Pro Finale',
    'Ch.5 Trick & Dual',
    'Ch.6 Gadgets & Bosses',
    'Ch.7 Jambo Journey',
    'Ch.8 Gadget Gauntlet',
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
      25 => 'Pinball Patio',
      26 => 'Millstream Lock',
      27 => 'Twin Meadow',
      28 => 'Backstreet Cat',
      29 => 'Bank Shot Gym',
      30 => 'Seagull Pier',
      31 => 'Portal Vault',
      32 => 'Turbine Wash',
      33 => 'Cryo Crater',
      34 => 'Gale Sponge',
      35 => 'Sensor Bot',
      36 => 'Carousel Boss',
      37 => 'Matatu Stage',
      38 => 'Shamba Dawn',
      39 => 'Nairobi Roof',
      40 => 'Savannah Acacia',
      41 => 'Jiko Kitchen',
      42 => 'Mombasa Dhow',
      43 => 'Bounce Primer',
      44 => 'Prism Fan',
      45 => 'Slow Tunnel',
      46 => 'Switch Gate',
      47 => 'Paddle Flip',
      48 => 'Gadget Boss',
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
      physicsProps: [
        PhysicsPropSpec(
          kind: PhysicsPropKind.rubberDuck,
          center: Offset(475, 456),
          radius: 14.0,
        ),
      ],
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
      hint: 'High pressure! Ease back on power to splash the pond.',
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
      hasSteamUpdraft: true,
      patienceDrainPerSec: 5.1,
      hint: 'Heavy gravity & rising steam drafts—douse the logs!',
    ),
    LevelConfig(
      index: 5,
      title: 'Road-Trip Bottle',
      subtitle: 'Tight highway rest stop! Feather gentle pressure into the bottle.',
      scene: LevelScene.roadside,
      targetKind: TargetKind.bottle,
      outfit: CharacterOutfit.hoodie,
      stance: CharacterStance.crouching,
      physics: PhysicsParams(density: 1.05, thrust: 1.02, spread: 0.05),
      toiletX: 650.0,
      bowlRimY: 410.0,
      bowlHalfWidth: 32.0,
      fragileSplashBack: true,
      patienceDrainPerSec: 5.2,
      hint: 'Narrow mouth! Feather pressure smoothly on FLOW for less splash-back.',
    ),
    LevelConfig(
      index: 6,
      title: 'Bobbing Rowboat',
      subtitle: 'Balance on the dock, grab the coin ring & fill the drifting boat!',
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
      coinRings: [
        CoinRing(center: Offset(490, 210), radius: 30, coins: 3),
      ],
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
      physicsProps: [
        PhysicsPropSpec(kind: PhysicsPropKind.cup, center: Offset(335, 454)),
        PhysicsPropSpec(kind: PhysicsPropKind.cup, center: Offset(367, 454)),
        PhysicsPropSpec(kind: PhysicsPropKind.cup, center: Offset(351, 422)),
      ],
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
      coinRings: [
        CoinRing(center: Offset(500, 175), radius: 30, coins: 4),
      ],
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
      hasSteamUpdraft: true,
      patienceDrainPerSec: 6.3,
      hint: 'Thermal tailwind & steam updrafts carry far—keep a low angle!',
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
      physicsProps: [
        PhysicsPropSpec(
          kind: PhysicsPropKind.beachBall,
          center: Offset(500, 444),
          radius: 22.0,
        ),
      ],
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
      coinRings: [
        CoinRing(center: Offset(545, 165), radius: 28, coins: 3),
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

  static const List<LevelConfig> trickPuzzles = [
    LevelConfig(
      index: 25,
      title: 'Pinball Courtyard',
      subtitle: 'Ricochet off bouncy brass bumpers & thread the gold coin ring!',
      scene: LevelScene.courtyard,
      targetKind: TargetKind.fountain,
      outfit: CharacterOutfit.casual,
      stance: CharacterStance.standing,
      physics: PhysicsParams(density: 0.96, thrust: 1.18, spread: 0.08),
      toiletX: 775.0,
      bowlRimY: 365.0,
      bowlHalfWidth: 54.0,
      bumpers: [
        BumpCircle(center: Offset(470, 260), radius: 26, restitution: 0.92),
        BumpCircle(center: Offset(600, 195), radius: 22, restitution: 0.88),
      ],
      coinRings: [
        CoinRing(center: Offset(535, 130), radius: 28, coins: 4),
      ],
      physicsProps: [
        PhysicsPropSpec(
          kind: PhysicsPropKind.seesaw,
          center: Offset(525, 340),
          halfWidth: 52,
          halfHeight: 7,
        ),
        PhysicsPropSpec(kind: PhysicsPropKind.cup, center: Offset(595, 454)),
        PhysicsPropSpec(kind: PhysicsPropKind.cup, center: Offset(627, 454)),
        PhysicsPropSpec(kind: PhysicsPropKind.cup, center: Offset(611, 422)),
      ],
      patienceDrainPerSec: 4.5,
      hint: 'Bounce off bumpers for combo points—or lob high through the coin ring!',
    ),
    LevelConfig(
      index: 26,
      title: 'Waterwheel Lock',
      subtitle: 'Spin the overhead brass waterwheel to pop the royal latch open!',
      scene: LevelScene.palace,
      targetKind: TargetKind.goldenThrone,
      outfit: CharacterOutfit.king,
      stance: CharacterStance.standing,
      physics: PhysicsParams(density: 1.0, thrust: 1.15, spread: 0.09),
      toiletX: 760.0,
      bowlRimY: 382.0,
      bowlHalfWidth: 46.0,
      startsWithLidClosed: true,
      waterwheel: Waterwheel(center: Offset(470, 225), radius: 34, requiredDrops: 18),
      patienceDrainPerSec: 4.2,
      bladderCapacity: 2.1,
      hint: 'Pour onto the spinning brass wheel first—or tap the lid directly!',
    ),
    LevelConfig(
      index: 27,
      title: 'Twin Flower Basins',
      subtitle: 'Dual-target lawn! Fill both the leafy bush and birdbath 50/50.',
      scene: LevelScene.park,
      targetKind: TargetKind.bush,
      outfit: CharacterOutfit.hiker,
      stance: CharacterStance.standing,
      physics: PhysicsParams(density: 1.02, thrust: 1.12, spread: 0.10),
      toiletX: 790.0,
      bowlRimY: 410.0,
      bowlHalfWidth: 48.0,
      secondaryTargetX: 540.0,
      secondaryTargetRimY: 375.0,
      secondaryTargetHalfWidth: 38.0,
      secondaryTargetKind: TargetKind.birdbath,
      bladderCapacity: 2.0,
      patienceDrainPerSec: 4.6,
      hint: 'Dual targets! Split your stream smoothly between the birdbath and bush.',
    ),
    LevelConfig(
      index: 28,
      title: 'Alley Cat Patrol',
      subtitle: 'A sassy cat patrols the alley—time your arc cleanly overhead!',
      scene: LevelScene.alley,
      targetKind: TargetKind.drain,
      outfit: CharacterOutfit.hoodie,
      stance: CharacterStance.standing,
      physics: PhysicsParams(density: 1.15, thrust: 1.12, spread: 0.11, draft: -0.2),
      toiletX: 760.0,
      bowlRimY: 458.0,
      bowlHalfWidth: 50.0,
      movingBlocker: MovingBlocker(minX: 380, maxX: 650, y: 422, width: 52, speed: 125, kind: 'cat'),
      coinRings: [
        CoinRing(center: Offset(515, 240), radius: 28, coins: 3),
      ],
      patienceDrainPerSec: 4.8,
      hint: 'Arc high above the strutting cat into the storm drain!',
    ),
    LevelConfig(
      index: 29,
      title: 'Mirror Swish Studio',
      subtitle: 'Low blocker seals the lane—bank off the high mirror into the hoop!',
      scene: LevelScene.basketballCourt,
      targetKind: TargetKind.basketballHoop,
      outfit: CharacterOutfit.casual,
      stance: CharacterStance.tiptoe,
      physics: PhysicsParams(density: 0.94, thrust: 1.32, spread: 0.06),
      toiletX: 790.0,
      bowlRimY: 292.0,
      bowlHalfWidth: 44.0,
      deflectors: [
        BounceSurface(
          start: Offset(430, 395),
          end: Offset(430, 210),
          restitution: 0.45,
          label: 'Blocker Wall',
        ),
        BounceSurface(
          start: Offset(390, 92),
          end: Offset(575, 118),
          restitution: 0.92,
          label: 'Bank Mirror',
        ),
      ],
      coinRings: [
        CoinRing(center: Offset(640, 190), radius: 26, coins: 4),
      ],
      patienceDrainPerSec: 4.5,
      bladderCapacity: 2.0,
      hint: 'Aim high into the overhead mirror to bank a clean swish!',
    ),
    LevelConfig(
      index: 30,
      title: 'Pier Seagull Finale',
      subtitle: 'Swooping seagull, pinball buoy & twin coin rings over rough waves!',
      scene: LevelScene.pier,
      targetKind: TargetKind.rowboat,
      outfit: CharacterOutfit.sailor,
      stance: CharacterStance.balancing,
      physics: PhysicsParams(density: 1.02, thrust: 1.24, spread: 0.12, draft: -0.42),
      toiletX: 775.0,
      bowlRimY: 424.0,
      bowlHalfWidth: 50.0,
      toiletBobAmplitude: 14.0,
      toiletBobSpeed: 1.8,
      bumpers: [
        BumpCircle(center: Offset(560, 295), radius: 23, restitution: 0.88, label: 'Buoy'),
      ],
      movingBlocker: MovingBlocker(minX: 410, maxX: 690, y: 205, width: 54, speed: 145, kind: 'seagull'),
      coinRings: [
        CoinRing(center: Offset(470, 145), radius: 26, coins: 5),
      ],
      patienceDrainPerSec: 5.0,
      bladderCapacity: 2.1,
      hint: 'Dodge the seagull, ride the buoy bounce, and splash the boat!',
    ),
  ];

  static const List<LevelConfig> madScienceAndBosses = [
    LevelConfig(
      index: 31,
      title: 'Portal Vault',
      subtitle: 'Shoot forward through the Blue Portal to rain from the Orange Portal behind the vault wall!',
      scene: LevelScene.submarine,
      targetKind: TargetKind.porthole,
      outfit: CharacterOutfit.astronaut,
      stance: CharacterStance.standing,
      physics: PhysicsParams(density: 0.98, thrust: 1.18, spread: 0.06),
      toiletX: 790.0,
      bowlRimY: 428.0,
      bowlHalfWidth: 50.0,
      deflectors: [
        BounceSurface(
          start: Offset(625, 465),
          end: Offset(625, 220),
          restitution: 0.4,
          label: 'Vault Wall',
        ),
      ],
      portals: [
        PortalPair(
          entry: Offset(390, 295),
          exit: Offset(745, 165),
          radius: 26,
          exitAngleDeg: -72.0,
        ),
      ],
      coinRings: [
        CoinRing(center: Offset(765, 295), radius: 26, coins: 4),
      ],
      patienceDrainPerSec: 4.4,
      bladderCapacity: 2.1,
      hint: 'Shoot into the Blue Portal to warp directly behind the wall!',
    ),
    LevelConfig(
      index: 32,
      title: 'Turbine & Soap Bubbles',
      subtitle: 'Ride the upward floor turbine fan & pop drifting soap bubbles for bonus coins!',
      scene: LevelScene.restroom,
      targetKind: TargetKind.urinal,
      outfit: CharacterOutfit.casual,
      stance: CharacterStance.standing,
      physics: PhysicsParams(density: 1.08, thrust: 1.12, spread: 0.10),
      toiletX: 785.0,
      bowlRimY: 365.0,
      bowlHalfWidth: 46.0,
      airVents: [
        AirVent(center: Offset(470, 355), radius: 68, forceX: 110, forceY: -760),
      ],
      soapBubbles: [
        SoapBubble(startCenter: Offset(430, 200), radius: 22, coins: 2),
        SoapBubble(startCenter: Offset(600, 170), radius: 24, coins: 3),
      ],
      patienceDrainPerSec: 4.6,
      bladderCapacity: 2.0,
      hint: 'Aim through the floor fan plume to lift cleanly into the urinal!',
    ),
    LevelConfig(
      index: 33,
      title: 'Cryo Gravity Vortex',
      subtitle: 'Use the Zero-G Purple Vortex to curve around & melt the Ice Barrier!',
      scene: LevelScene.snow,
      targetKind: TargetKind.snowPile,
      outfit: CharacterOutfit.hiker,
      stance: CharacterStance.crouching,
      physics: PhysicsParams(density: 0.85, thrust: 1.24, spread: 0.08),
      toiletX: 790.0,
      bowlRimY: 438.0,
      bowlHalfWidth: 50.0,
      gravityOrbs: [
        GravityOrb(center: Offset(490, 235), radius: 110, strength: 620),
      ],
      iceBlocks: [
        IceBlock(rect: Rect.fromLTWH(640, 295, 28, 175), maxHp: 12),
      ],
      patienceDrainPerSec: 4.5,
      bladderCapacity: 2.3,
      hint: 'Orbit above the Vortex OR melt through the Ice Cube barrier!',
    ),
    LevelConfig(
      index: 34,
      title: 'Weathervane & Sponge',
      subtitle: 'Splash the brass weathervane to flip fierce headwinds into tailwinds!',
      scene: LevelScene.courtyard,
      targetKind: TargetKind.fountain,
      outfit: CharacterOutfit.sailor,
      stance: CharacterStance.balancing,
      physics: PhysicsParams(density: 1.0, thrust: 1.22, spread: 0.11, draft: -0.68),
      toiletX: 785.0,
      bowlRimY: 360.0,
      bowlHalfWidth: 48.0,
      windVane: WindVane(center: Offset(380, 205), radius: 26),
      spongePad: SpongePad(rect: Rect.fromLTWH(520, 285, 76, 22), capacity: 12),
      patienceDrainPerSec: 4.8,
      bladderCapacity: 2.1,
      hint: 'Hit the Weathervane first to reverse wind—avoid soaking the sponge!',
    ),
    LevelConfig(
      index: 35,
      title: 'BOSS: Sensor-Lid Bot',
      subtitle: 'Auto-sensor slams the lid every 3.5s! Splash its glowing red eye to stun it!',
      scene: LevelScene.bathroom,
      targetKind: TargetKind.toilet,
      outfit: CharacterOutfit.worker,
      stance: CharacterStance.standing,
      physics: PhysicsParams(density: 1.02, thrust: 1.18, spread: 0.09),
      toiletX: 755.0,
      bowlRimY: 382.0,
      bowlHalfWidth: 46.0,
      isSensorBoss: true,
      sensorCenter: Offset(755, 250),
      toiletSlideAmplitude: 42.0,
      toiletSlideSpeed: 1.15,
      patienceDrainPerSec: 5.0,
      bladderCapacity: 2.2,
      hint: 'BOSS: Splash the red Sensor Eye above the toilet to lock the lid open!',
    ),
    LevelConfig(
      index: 36,
      title: 'BOSS: Dish Carousel',
      subtitle: 'Three rotating bowls! Pour into the shimmering Gold Dish—avoid foaming Soap Bowls!',
      scene: LevelScene.kitchen,
      targetKind: TargetKind.sink,
      outfit: CharacterOutfit.chef,
      stance: CharacterStance.tiptoe,
      physics: PhysicsParams(density: 1.04, thrust: 1.25, spread: 0.10),
      toiletX: 760.0,
      bowlRimY: 365.0,
      bowlHalfWidth: 46.0,
      isCarouselBoss: true,
      hasSteamUpdraft: true,
      surgeIntervalSec: 4.5,
      deflectors: [
        BounceSurface(
          start: Offset(470, 120),
          end: Offset(470, 220),
          restitution: 0.35,
          label: 'Curtain',
          oscillateY: 55,
          oscillateSpeed: 1.5,
        ),
      ],
      patienceDrainPerSec: 5.2,
      bladderCapacity: 2.25,
      hint: 'BOSS: Watch which bowl glows Gold and dodge the foamy decoys!',
    ),
  ];

  static List<LevelConfig> get allCampaignAndPuzzles => [
        ...campaign,
        ...trickPuzzles,
        ...madScienceAndBosses,
        ...LevelsCh78.all,
      ];

  static LevelConfig forCampaignIndex(int index) {
    final all = allCampaignAndPuzzles;
    final clamped = index.clamp(1, all.length);
    return all[clamped - 1];
  }

  /// Boss Rush gauntlet (classic bosses + Ch.8 finale).
  static LevelConfig bossRushStage(int roundIndex) {
    const order = [35, 36, 48, 34, 30];
    final targetIdx = order[(roundIndex - 1) % order.length];
    final base = forCampaignIndex(targetIdx);
    return LevelConfig(
      index: roundIndex,
      title: 'Boss #$roundIndex • ${base.title}',
      subtitle: base.subtitle,
      scene: base.scene,
      targetKind: base.targetKind,
      outfit: base.outfit,
      stance: base.stance,
      physics: base.physics,
      toiletX: base.toiletX,
      bowlRimY: base.bowlRimY,
      bowlHalfWidth: base.bowlHalfWidth,
      startsWithLidClosed: base.startsWithLidClosed,
      toiletBobAmplitude: base.toiletBobAmplitude,
      toiletSlideAmplitude: base.toiletSlideAmplitude,
      deflectors: base.deflectors,
      bumpers: base.bumpers,
      coinRings: base.coinRings,
      waterwheel: base.waterwheel,
      movingBlocker: base.movingBlocker,
      windVane: base.windVane,
      spongePad: base.spongePad,
      bouncePads: base.bouncePads,
      splitterPrisms: base.splitterPrisms,
      slowMoZones: base.slowMoZones,
      pressureSwitches: base.pressureSwitches,
      rotatingPaddles: base.rotatingPaddles,
      gravityFlipStrips: base.gravityFlipStrips,
      windTunnels: base.windTunnels,
      portals: base.portals,
      airVents: base.airVents,
      gravityOrbs: base.gravityOrbs,
      iceBlocks: base.iceBlocks,
      soapBubbles: base.soapBubbles,
      isSensorBoss: base.isSensorBoss,
      sensorCenter: base.sensorCenter,
      isCarouselBoss: base.isCarouselBoss,
      hasSteamUpdraft: base.hasSteamUpdraft,
      patienceDrainPerSec: base.patienceDrainPerSec + 0.4,
      bladderCapacity: base.bladderCapacity + 0.25,
    );
  }

  /// One-shot charged burst puzzle stages with Portals & Bank Mirrors.
  static LevelConfig burstPuzzleStage(int roundIndex) {
    final idx = ((roundIndex - 1) % 3) + 1;
    if (idx == 1) {
      return LevelConfig(
        index: roundIndex,
        title: 'Burst #$roundIndex • Portal Shot',
        subtitle: 'Hold FLOW to charge a concentrated water burst, release to teleport!',
        scene: LevelScene.submarine,
        targetKind: TargetKind.porthole,
        outfit: CharacterOutfit.astronaut,
        stance: CharacterStance.standing,
        physics: const PhysicsParams(density: 0.95, thrust: 1.25, spread: 0.02),
        toiletX: 790,
        bowlRimY: 428,
        bowlHalfWidth: 52,
        targetBowlDrops: 45,
        bladderCapacity: 3.0,
        patienceDrainPerSec: 3.2,
        portals: const [
          PortalPair(entry: Offset(420, 260), exit: Offset(755, 165), exitAngleDeg: -75),
        ],
        deflectors: const [
          BounceSurface(start: Offset(620, 465), end: Offset(620, 210), label: 'Shield'),
        ],
        hint: 'Charge & release into the Blue Portal!',
      );
    }
    if (idx == 2) {
      return LevelConfig(
        index: roundIndex,
        title: 'Burst #$roundIndex • Mirror Bank',
        subtitle: 'Charge a tight burst and ricochet cleanly off the top Mirror!',
        scene: LevelScene.basketballCourt,
        targetKind: TargetKind.basketballHoop,
        outfit: CharacterOutfit.casual,
        stance: CharacterStance.tiptoe,
        physics: const PhysicsParams(density: 0.94, thrust: 1.32, spread: 0.02),
        toiletX: 790,
        bowlRimY: 292,
        bowlHalfWidth: 46,
        targetBowlDrops: 45,
        bladderCapacity: 3.0,
        patienceDrainPerSec: 3.2,
        deflectors: const [
          BounceSurface(start: Offset(430, 410), end: Offset(430, 215), label: 'Wall'),
          BounceSurface(
              start: Offset(390, 95),
              end: Offset(585, 122),
              restitution: 0.94,
              label: 'Bank Mirror'),
        ],
        hint: 'Charge power & release toward the top mirror!',
      );
    }
    return LevelConfig(
      index: roundIndex,
      title: 'Burst #$roundIndex • Vortex Curve',
      subtitle: 'Charge burst through the Zero-G Vortex to curve behind blocks!',
      scene: LevelScene.moon,
      targetKind: TargetKind.crater,
      outfit: CharacterOutfit.astronaut,
      stance: CharacterStance.floating,
      physics: const PhysicsParams(density: 0.52, thrust: 1.12, spread: 0.02),
      toiletX: 805,
      bowlRimY: 438,
      bowlHalfWidth: 56,
      targetBowlDrops: 45,
      bladderCapacity: 3.0,
      patienceDrainPerSec: 3.2,
      gravityOrbs: const [
        GravityOrb(center: Offset(510, 240), radius: 115, strength: 640),
      ],
      hint: 'Hold FLOW to charge, release near the vortex rim!',
    );
  }

  /// Shared-center Golden Fountain for Simultaneous 2P Split Duel!
  static LevelConfig splitDuelStage() {
    return const LevelConfig(
      index: 99,
      title: '2P Fountain Duel',
      subtitle: 'Both players race at once from Left & Right to fill the Center Fountain!',
      scene: LevelScene.courtyard,
      targetKind: TargetKind.goldenThrone,
      outfit: CharacterOutfit.festival,
      stance: CharacterStance.standing,
      physics: PhysicsParams(density: 1.0, thrust: 1.15, spread: 0.08),
      toiletX: 500.0,
      bowlRimY: 412.0,
      bowlHalfWidth: 54.0,
      targetBowlDrops: 60,
      bladderCapacity: 3.5,
      patienceDrainPerSec: 0.0,
      maxMessDrops: 9999,
      hint: 'Left vs Right simultaneously—first player to fill 100% wins!',
    );
  }

  /// Deterministic daily level using calendar date so every player gets the same wacky daily test.
  static LevelConfig dailyChallenge(DateTime date) {
    final daySeed = date.year * 10000 + date.month * 100 + date.day;
    final base = endlessLevel(4 + (daySeed % 9), seed: daySeed);
    final label = '${date.month}/${date.day}';
    return LevelConfig(
      index: 100 + (daySeed % 899),
      title: 'Daily $label • ${worldLabelForLevel(((daySeed % 24) + 1))}',
      subtitle: 'Daily seeded challenge! Clear once today for 2x Coins.',
      scene: base.scene,
      targetKind: base.targetKind,
      outfit: base.outfit,
      stance: base.stance,
      physics: base.physics,
      toiletX: base.toiletX,
      bowlRimY: base.bowlRimY,
      bowlHalfWidth: base.bowlHalfWidth,
      startsWithLidClosed: base.startsWithLidClosed,
      toiletBobAmplitude: base.toiletBobAmplitude,
      toiletSlideAmplitude: base.toiletSlideAmplitude,
      surgeIntervalSec: base.surgeIntervalSec,
      bumpers: [
        BumpCircle(
          center: Offset(460.0 + (daySeed % 110), 210.0 + (daySeed % 65)),
          radius: 22,
        ),
      ],
      coinRings: [
        CoinRing(
          center: Offset(500.0 + (daySeed % 90), 140.0 + (daySeed % 50)),
          radius: 27,
          coins: 5,
        ),
      ],
      patienceDrainPerSec: 4.9,
      bladderCapacity: 1.9,
      hint: 'Daily seeded run! Snag the coin ring on your way down.',
    );
  }

  /// Fast micro-target levels tailored for 60-Second Blitz rush.
  static LevelConfig blitzTarget(int roundIndex, {int seed = 4242}) {
    final rng = math.Random(seed + roundIndex * 4099);
    final base = campaign[rng.nextInt(campaign.length)];
    final tx = 620.0 + rng.nextDouble() * 190.0;
    return LevelConfig(
      index: roundIndex,
      title: 'Blitz #$roundIndex • ${base.title}',
      subtitle: 'Quick target—fill fast before time runs out!',
      scene: base.scene,
      targetKind: base.targetKind,
      outfit: base.outfit,
      stance: CharacterStance.values[rng.nextInt(CharacterStance.values.length)],
      physics: PhysicsParams(
        density: (0.85 + rng.nextDouble() * 0.45),
        thrust: (0.98 + rng.nextDouble() * 0.35),
        spread: 0.08 + rng.nextDouble() * 0.16,
        draft: roundIndex >= 3 ? (rng.nextDouble() * 0.7 - 0.35) : 0.0,
      ),
      toiletX: tx,
      bowlRimY: base.bowlRimY,
      bowlHalfWidth: math.max(40.0, base.bowlHalfWidth),
      targetBowlDrops: 38,
      bladderCapacity: 2.5,
      maxMessDrops: 72,
      patienceDrainPerSec: 0.0, // Blitz uses global 60s countdown clock!
      coinRings: roundIndex.isEven
          ? [
              CoinRing(
                center: Offset(470 + rng.nextDouble() * 90, 170 + rng.nextDouble() * 70),
                radius: 28,
                coins: 2,
              ),
            ]
          : const [],
    );
  }

  /// Quiet night-ninja stage where rim clanks and floor puddles spike Noise!
  static LevelConfig stealthStage(int roundIndex) {
    final presets = [campaign[0], campaign[4], campaign[11], campaign[15], campaign[20]];
    final base = presets[(roundIndex - 1) % presets.length];
    return LevelConfig(
      index: roundIndex,
      title: 'Stealth #$roundIndex • ${base.title}',
      subtitle: 'Shhh! Aim dead-center water. Floor spills & rim hits wake the sleeper!',
      scene: base.scene,
      targetKind: base.targetKind,
      outfit: CharacterOutfit.pajamas,
      stance: base.stance,
      physics: PhysicsParams(
        density: base.physics.density,
        thrust: base.physics.thrust,
        spread: math.min(0.11, base.physics.spread),
        draft: roundIndex >= 2 ? 0.25 * (roundIndex.isEven ? 1 : -1) : 0.0,
      ),
      toiletX: base.toiletX,
      bowlRimY: base.bowlRimY,
      bowlHalfWidth: base.bowlHalfWidth,
      startsWithLidClosed: false,
      fragileSplashBack: true,
      patienceDrainPerSec: 3.6,
      bladderCapacity: 1.9,
      hint: 'Stealth mode! Center bullseyes stay silent; misses make noise.',
    );
  }

  /// Generates wildly varied Endless rounds across the full catalog.
  static LevelConfig endlessLevel(int streakIndex, {int? seed}) {
    final rng = math.Random((seed ?? 9173) + streakIndex * 7919);
    final difficulty = (streakIndex - 1).clamp(0, 20) / 20.0;
    final pool = streakIndex >= 8
        ? allCampaignAndPuzzles
        : campaign;

    final pick = rng.nextInt(pool.length);
    final base = pool[pick];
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

    final gadgetsLate = streakIndex >= 10;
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
      bouncePads: gadgetsLate && rng.nextBool()
          ? [
              BouncePad(
                center: Offset(450 + rng.nextDouble() * 80, 300 + rng.nextDouble() * 40),
              ),
            ]
          : const [],
      windTunnels: gadgetsLate && rng.nextDouble() < 0.4
          ? [
              WindTunnel(
                rect: Rect.fromLTWH(380, 210, 180, 80),
                forceX: 400 + rng.nextDouble() * 300,
              ),
            ]
          : const [],
      slowMoZones: gadgetsLate && rng.nextDouble() < 0.35
          ? [
              SlowMoBubbleZone(
                center: Offset(480 + rng.nextDouble() * 60, 250),
                radius: 60,
              ),
            ]
          : const [],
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
