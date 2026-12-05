import 'dart:ui';
import '../theme/app_theme.dart';

/// Core physics parameters governing the stream in a level.
class PhysicsParams {
  const PhysicsParams({
    required this.density,
    required this.thrust,
    required this.spread,
    this.draft = 0.0,
    this.grogginess = 0.0,
  });

  final double density;
  final double thrust;
  final double spread;
  final double draft;
  final double grogginess;

  PhysicsParams copyWith({
    double? density,
    double? thrust,
    double? spread,
    double? draft,
    double? grogginess,
  }) {
    return PhysicsParams(
      density: density ?? this.density,
      thrust: thrust ?? this.thrust,
      spread: spread ?? this.spread,
      draft: draft ?? this.draft,
      grogginess: grogginess ?? this.grogginess,
    );
  }
}

/// 24 distinct visual environments.
enum LevelScene {
  bathroom,
  park,
  forestPond,
  campfire,
  roadside,
  pier,
  construction,
  restroom,
  desert,
  courtyard,
  snow,
  kitchen,
  festival,
  moon,
  alley,
  palace,
  volcano,
  golfCourse,
  poolParty,
  basketballCourt,
  aquarium,
  submarine,
  treehouse,
  stadium,
}

/// 24 distinct physical target objects.
enum TargetKind {
  toilet('BOWL'),
  bush('BUSH'),
  pond('POND'),
  campfire('FIRE'),
  bottle('BOTTLE'),
  rowboat('BOAT'),
  bucket('BUCKET'),
  urinal('URINAL'),
  oasis('OASIS'),
  fountain('BASIN'),
  snowPile('SNOW'),
  sink('SINK'),
  trough('TROUGH'),
  crater('CRATER'),
  drain('DRAIN'),
  goldenThrone('THRONE'),
  hotSpring('SPRING'),
  golfCup('CUP'),
  poolFloat('FLOAT'),
  basketballHoop('HOOP'),
  fishbowl('TANK'),
  porthole('HATCH'),
  birdbath('BATH'),
  trophyCup('TROPHY');

  const TargetKind(this.gaugeLabel);
  final String gaugeLabel;
}

enum CharacterOutfit {
  pajamas,
  hiker,
  camper,
  hoodie,
  sailor,
  worker,
  casual,
  chef,
  festival,
  astronaut,
  king,
}

enum CharacterStance {
  standing,
  crouching,
  tiptoe,
  balancing,
  wobbly,
  floating,
}

/// Consumable gameplay supply boosts purchasable with earned coins.
enum SupplyKind {
  extraTime(
    id: 'extra_time',
    title: 'Extra Time',
    shortLabel: '+Time',
    description: 'Adds +40% Patience immediately mid-round.',
    cost: 25,
    maxStock: 5,
  ),
  extraChance(
    id: 'extra_chance',
    title: 'Extra Chance',
    shortLabel: '+1 Life',
    description: 'Grants +1 Heart or continues a failed run.',
    cost: 40,
    maxStock: 3,
  ),
  steadyHand(
    id: 'steady_hand',
    title: 'Steady Aim',
    shortLabel: 'Steady',
    description: 'Cuts aim wobble & spray spread by 50% for the round.',
    cost: 30,
    maxStock: 5,
  ),
  reserveTank(
    id: 'reserve_tank',
    title: 'Reserve Tank',
    shortLabel: '+Tank',
    description: 'Refills +30% tank capacity mid-round for calibration.',
    cost: 25,
    maxStock: 5,
  );

  const SupplyKind({
    required this.id,
    required this.title,
    required this.shortLabel,
    required this.description,
    required this.cost,
    required this.maxStock,
  });

  final String id;
  final String title;
  final String shortLabel;
  final String description;
  final int cost;
  final int maxStock;
}

class BounceSurface {
  const BounceSurface({
    required this.start,
    required this.end,
    this.restitution = 0.72,
    this.label = 'Shelf',
    this.oscillateX = 0.0,
    this.oscillateY = 0.0,
    this.oscillateSpeed = 1.8,
  });

  final Offset start;
  final Offset end;
  final double restitution;
  final String label;
  final double oscillateX;
  final double oscillateY;
  final double oscillateSpeed;

  bool get isMirror => label.toLowerCase().contains('mirror');
  bool get isCurtain => label.toLowerCase().contains('curtain');
}

class LevelConfig {
  const LevelConfig({
    required this.index,
    required this.title,
    required this.subtitle,
    required this.physics,
    this.scene = LevelScene.bathroom,
    this.targetKind = TargetKind.toilet,
    this.outfit = CharacterOutfit.pajamas,
    this.stance = CharacterStance.standing,
    this.toiletX = 720.0,
    this.bowlRimY = 382.0,
    this.bowlHalfWidth = 46.0,
    this.startsWithLidClosed = false,
    this.patienceDrainPerSec = 5.2,
    this.bladderCapacity = 1.65,
    this.maxMessDrops = 56,
    this.targetBowlDrops = 85,
    this.toiletBobAmplitude = 0.0,
    this.toiletBobSpeed = 1.6,
    this.toiletSlideAmplitude = 0.0,
    this.toiletSlideSpeed = 1.35,
    this.surgeIntervalSec = 0.0,
    this.deflectors = const [],
    this.hint,
  });

  final int index;
  final String title;
  final String subtitle;
  final PhysicsParams physics;
  final LevelScene scene;
  final TargetKind targetKind;
  final CharacterOutfit outfit;
  final CharacterStance stance;
  final double toiletX;
  final double bowlRimY;
  final double bowlHalfWidth;
  final bool startsWithLidClosed;
  final double patienceDrainPerSec;
  final double bladderCapacity;
  final int maxMessDrops;
  final int targetBowlDrops;
  final double toiletBobAmplitude;
  final double toiletBobSpeed;
  final double toiletSlideAmplitude;
  final double toiletSlideSpeed;
  final double surgeIntervalSec;
  final List<BounceSurface> deflectors;
  final String? hint;

  bool get hasLiftableLid =>
      targetKind == TargetKind.toilet ||
      targetKind == TargetKind.goldenThrone ||
      startsWithLidClosed;
}

enum GameMode {
  campaignSingle,
  classicSurvival,
  endless,
  sandbox,
}

enum GamePhase {
  playing,
  paused,
  won,
  lostAttempt,
  gameOver,
}

enum FailReason {
  none,
  patienceOut,
  messOverflow,
  bladderEmpty,
}

enum EngineEvent {
  splashIn,
  bullseyeHit,
  rimClink,
  floorSplat,
  lidFlipped,
  physicsShifted,
  levelWon,
  attemptFailed,
}

class StreamParticle {
  StreamParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
    required this.emissionId,
    required this.seq,
  });

  double x;
  double y;
  double vx;
  double vy;
  final double radius;
  final int emissionId;
  final int seq;
  bool bounced = false;
  bool alive = true;
}

class SplashBurstParticle {
  SplashBurstParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
    required this.color,
    this.life = 1.0,
    this.decay = 2.6,
  });

  double x;
  double y;
  double vx;
  double vy;
  final double radius;
  final Color color;
  double life;
  final double decay;
}

class FloatingCallout {
  FloatingCallout({
    required this.x,
    required this.y,
    required this.text,
    required this.color,
    this.life = 1.0,
  });

  double x;
  double y;
  final String text;
  final Color color;
  double life;
}

class PuddleDecal {
  PuddleDecal({
    required this.x,
    required this.y,
    required this.radiusX,
    required this.radiusY,
    required this.isWall,
  });

  final double x;
  final double y;
  final double radiusX;
  final double radiusY;
  final bool isWall;
}

class WaterRipple {
  WaterRipple({
    required this.xOffset,
    this.progress = 0.0,
    this.isBullseye = false,
  });

  final double xOffset;
  double progress;
  final bool isBullseye;
}

class LevelResult {
  const LevelResult({
    required this.levelIndex,
    required this.stars,
    required this.accuracy,
    required this.messPercent,
    required this.elapsedSec,
    required this.score,
    required this.maxCombo,
    required this.bullseyeRatio,
    this.coinsEarned = 0,
  });

  final int levelIndex;
  final int stars;
  final double accuracy;
  final double messPercent;
  final double elapsedSec;
  final int score;
  final int maxCombo;
  final double bullseyeRatio;
  final int coinsEarned;

  LevelResult copyWith({int? coinsEarned}) {
    return LevelResult(
      levelIndex: levelIndex,
      stars: stars,
      accuracy: accuracy,
      messPercent: messPercent,
      elapsedSec: elapsedSec,
      score: score,
      maxCombo: maxCombo,
      bullseyeRatio: bullseyeRatio,
      coinsEarned: coinsEarned ?? this.coinsEarned,
    );
  }
}

class PlayerProgress {
  const PlayerProgress({
    required this.highestUnlockedLevel,
    required this.starsByLevel,
    required this.bestAccuracyByLevel,
    required this.endlessBestScore,
    required this.endlessBestStreak,
    required this.totalFlushes,
    required this.coins,
    required this.supplies,
    required this.sfxEnabled,
    required this.hapticsEnabled,
    required this.toggleFlowMode,
    required this.autoFlowOnAim,
    required this.tiltToAim,
    required this.reducedMotion,
    required this.showTrajectoryHint,
    required this.selectedTheme,
  });

  factory PlayerProgress.initial() {
    return const PlayerProgress(
      highestUnlockedLevel: 1,
      starsByLevel: {},
      bestAccuracyByLevel: {},
      endlessBestScore: 0,
      endlessBestStreak: 0,
      totalFlushes: 0,
      coins: 30,
      supplies: {
        SupplyKind.extraTime: 1,
        SupplyKind.extraChance: 0,
        SupplyKind.steadyHand: 0,
        SupplyKind.reserveTank: 1,
      },
      sfxEnabled: true,
      hapticsEnabled: true,
      toggleFlowMode: false,
      autoFlowOnAim: false,
      tiltToAim: false,
      reducedMotion: false,
      showTrajectoryHint: false,
      selectedTheme: BathroomTheme.autoChapter,
    );
  }

  final int highestUnlockedLevel;
  final Map<int, int> starsByLevel;
  final Map<int, double> bestAccuracyByLevel;
  final int endlessBestScore;
  final int endlessBestStreak;
  final int totalFlushes;
  final int coins;
  final Map<SupplyKind, int> supplies;
  final bool sfxEnabled;
  final bool hapticsEnabled;
  final bool toggleFlowMode;
  final bool autoFlowOnAim;
  final bool tiltToAim;
  final bool reducedMotion;
  final bool showTrajectoryHint;
  final BathroomTheme selectedTheme;

  int get totalStars =>
      starsByLevel.values.fold<int>(0, (sum, value) => sum + value);

  int stockOf(SupplyKind kind) => supplies[kind] ?? 0;

  int get totalSupplyCount =>
      supplies.values.fold<int>(0, (sum, value) => sum + value);

  PlayerProgress copyWith({
    int? highestUnlockedLevel,
    Map<int, int>? starsByLevel,
    Map<int, double>? bestAccuracyByLevel,
    int? endlessBestScore,
    int? endlessBestStreak,
    int? totalFlushes,
    int? coins,
    Map<SupplyKind, int>? supplies,
    bool? sfxEnabled,
    bool? hapticsEnabled,
    bool? toggleFlowMode,
    bool? autoFlowOnAim,
    bool? tiltToAim,
    bool? reducedMotion,
    bool? showTrajectoryHint,
    BathroomTheme? selectedTheme,
  }) {
    return PlayerProgress(
      highestUnlockedLevel: highestUnlockedLevel ?? this.highestUnlockedLevel,
      starsByLevel: starsByLevel ?? this.starsByLevel,
      bestAccuracyByLevel: bestAccuracyByLevel ?? this.bestAccuracyByLevel,
      endlessBestScore: endlessBestScore ?? this.endlessBestScore,
      endlessBestStreak: endlessBestStreak ?? this.endlessBestStreak,
      totalFlushes: totalFlushes ?? this.totalFlushes,
      coins: coins ?? this.coins,
      supplies: supplies ?? this.supplies,
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      toggleFlowMode: toggleFlowMode ?? this.toggleFlowMode,
      autoFlowOnAim: autoFlowOnAim ?? this.autoFlowOnAim,
      tiltToAim: tiltToAim ?? this.tiltToAim,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      showTrajectoryHint: showTrajectoryHint ?? this.showTrajectoryHint,
      selectedTheme: selectedTheme ?? this.selectedTheme,
    );
  }
}
