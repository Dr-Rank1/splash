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

/// Distinct visual environment for each level.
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
}

/// Distinct physical target object to hit/fill.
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
  goldenThrone('THRONE');

  const TargetKind(this.gaugeLabel);
  final String gaugeLabel;
}

/// Distinct character outfit/gear.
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

/// Distinct character posture & movement behavior that affects aim origin!
enum CharacterStance {
  standing,
  crouching,
  tiptoe,
  balancing,
  wobbly,
  floating,
}

/// Optional angled deflector or blocking surface.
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

/// Configuration for a single level with unique world, target, outfit, & stance.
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
  });

  final int levelIndex;
  final int stars;
  final double accuracy;
  final double messPercent;
  final double elapsedSec;
  final int score;
  final int maxCombo;
  final double bullseyeRatio;
}

class PlayerProgress {
  const PlayerProgress({
    required this.highestUnlockedLevel,
    required this.starsByLevel,
    required this.bestAccuracyByLevel,
    required this.endlessBestScore,
    required this.endlessBestStreak,
    required this.totalFlushes,
    required this.sfxEnabled,
    required this.hapticsEnabled,
    required this.toggleFlowMode,
    required this.autoFlowOnAim,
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
      sfxEnabled: true,
      hapticsEnabled: true,
      toggleFlowMode: false,
      autoFlowOnAim: false,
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
  final bool sfxEnabled;
  final bool hapticsEnabled;
  final bool toggleFlowMode;
  final bool autoFlowOnAim;
  final bool reducedMotion;
  final bool showTrajectoryHint;
  final BathroomTheme selectedTheme;

  int get totalStars =>
      starsByLevel.values.fold<int>(0, (sum, value) => sum + value);

  PlayerProgress copyWith({
    int? highestUnlockedLevel,
    Map<int, int>? starsByLevel,
    Map<int, double>? bestAccuracyByLevel,
    int? endlessBestScore,
    int? endlessBestStreak,
    int? totalFlushes,
    bool? sfxEnabled,
    bool? hapticsEnabled,
    bool? toggleFlowMode,
    bool? autoFlowOnAim,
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
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      toggleFlowMode: toggleFlowMode ?? this.toggleFlowMode,
      autoFlowOnAim: autoFlowOnAim ?? this.autoFlowOnAim,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      showTrajectoryHint: showTrajectoryHint ?? this.showTrajectoryHint,
      selectedTheme: selectedTheme ?? this.selectedTheme,
    );
  }
}
