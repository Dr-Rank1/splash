import 'dart:ui';

import '../aim/aim_scheme.dart';
import '../aim/color_mode.dart';
import '../data/economy_config.dart';
import '../theme/app_theme.dart';

export '../aim/aim_scheme.dart' show AimScheme;
export '../aim/color_mode.dart'
    show ColorMode, ColorModePalette, HapticIntensity;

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

/// Distinct visual environments.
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
  // Chapter 7 — Jambo Journey
  matatuStage,
  shambaDawn,
  nairobiRooftop,
  savannahAcacia,
  jikoKitchen,
  mombasaHarbor,
}

/// Distinct physical target objects.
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
  trophyCup('TROPHY'),
  // Chapter 7 — hit geometry twins of bottle/bush/bucket/bush/campfire/rowboat
  jerrycan('CAN'),
  maizeRow('MAIZE'),
  waterTank('TANK'),
  acacia('TREE'),
  jiko('JIKO'),
  dhow('DHOW');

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

/// Unlockable headgear cosmetic wearable in any level or mode.
enum CharacterHat {
  stageDefault('default', 'Stage Outfit',
      description: 'Uses each stage’s native headgear.'),
  propellerCap('propeller', 'Propeller Cap',
      description: 'Spinning rainbow beanie blade.'),
  duckFloat('duck_hat', 'Duck Bandana',
      description: 'Cheerful sunny yellow bath band.'),
  wizardHat('wizard', 'Wizard Cone',
      description: 'Starry sapphire arcana hat.'),
  diverHelmet('diver', 'Brass Diver',
      description: 'Retro brass deep-sea porthole helm.'),
  crown('crown', 'Royal Crown', description: 'Golden monarch crown anywhere.'),
  cowboyHat('cowboy', 'Trail Cowboy',
      description: 'Wide brim and a jaunty red bandana.'),
  partyCone('party', 'Party Cone',
      description: 'Polka-dot celebration cone that wobbles.'),
  snorkelMask('snorkel', 'Snorkel Mask',
      description: 'Aqua mask with a curly breathing tube.'),
  flowerCrown('flower', 'Blossom Crown',
      description: 'Soft petals and leafy glow ring.');

  const CharacterHat(this.id, this.title, {required this.description});

  final String id;
  final String title;
  final String description;

  /// Coin cost from [EconomyConfig] (legacy values preserved).
  int get cost => EconomyConfig.hatCostById(id);

  static CharacterHat fromId(String? id) => CharacterHat.values.firstWhere(
        (h) => h.id == id,
        orElse: () => CharacterHat.stageDefault,
      );
}

/// Unlockable visual stream & trail styles.
enum StreamStyle {
  classic('classic', 'Golden Classic',
      description: 'Crisp signature golden arc.'),
  sparklingSoda('soda', 'Sparkling Soda',
      description: 'Clear bubbly fizz droplets.'),
  frostSlush('frost', 'Frost Slush', description: 'Chilled ice-blue shimmer.'),
  stardust('stardust', 'Azure Stardust',
      description: 'Cobalt & gold comet sparkles.'),
  goldenChampagne('champagne', 'Champagne',
      description: 'Rich warm fizz with sparkle rings.'),
  rainbowPrism('rainbow', 'Pastel Prism',
      description: 'Clean cycling pastel rainbow drops.'),
  custom('custom', 'Custom Dye', description: 'Pick any custom liquid color.'),
  lavaGlow('lava', 'Lava Glow', description: 'Molten orange-red ember stream.'),
  mintTea('mint', 'Mint Tea', description: 'Cool green tea droplets.'),
  neonPulse('neon', 'Neon Pulse', description: 'Electric magenta arc pulses.');

  const StreamStyle(this.id, this.title, {required this.description});

  final String id;
  final String title;
  final String description;

  int get cost => EconomyConfig.streamCostById(id);

  static StreamStyle fromId(String? id) => StreamStyle.values.firstWhere(
        (s) => s.id == id,
        orElse: () => StreamStyle.classic,
      );
}

/// Tiny animated pocket mascot perched beside the player.
enum CompanionPet {
  none('none', 'Solo Mode', description: 'Clean stage without a sidekick.'),
  rubberDuck('duck', 'Quack Buddy',
      description: 'Bouncy rubber duck cheering combos.'),
  frog('frog', 'Pond Frog',
      description: 'Green frog that hops on bullseyes.'),
  crab('crab', 'Pier Crab',
      description: 'Snappy beach crab waving claws.'),
  sleepyCat('cat', 'Dorm Cat', description: 'Covers eyes on floor spills!'),
  penguin('penguin', 'Chill Penguin',
      description: 'Waddles and flaps when you combo.'),
  otter('otter', 'River Otter',
      description: 'Floats on its back with a shiny pebble.'),
  pigeon('pigeon', 'City Pigeon',
      description: 'Pecks the floor and coos on bullseyes.');

  const CompanionPet(this.id, this.title, {required this.description});

  final String id;
  final String title;
  final String description;

  int get cost => EconomyConfig.petCostById(id);

  static CompanionPet fromId(String? id) => CompanionPet.values.firstWhere(
        (p) => p.id == id,
        orElse: () => CompanionPet.none,
      );
}

/// Sticker-book milestones granting modest coin bonuses.
enum AchievementId {
  sniper('sniper', 'Sniper Clean', '100% accuracy & 0 floor spill win.'),
  billiardPro(
      'billiard', 'Bank Wizard', 'Score bullseye via mirror or bumper bank.'),
  gentleman('gentleman', 'Lid Gentleman',
      'Win a closed-lid stage cleanly without hitting the lid.'),
  comboMaster(
      'combo25', 'Melody Streak', 'Hold 25x bullseyes in one streak.'),
  stealthGhost(
      'stealth', 'Silent Ninja', 'Clear a Stealth round under 40% noise.'),
  blitzRunner(
      'blitz', 'Blitz Sprinter', 'Clear 4+ targets in one 60s Blitz.'),
  dailyVictor('daily', 'Daily Regular', 'Beat any Daily Seed Challenge.'),
  campaignChampion(
      'champion', 'Grand Champion', 'Earn every campaign star.');

  const AchievementId(this.id, this.title, this.description);

  final String id;
  final String title;
  final String description;

  int get rewardCoins => EconomyConfig.achievementRewardById(id);

  static AchievementId? fromId(String? id) {
    for (final a in AchievementId.values) {
      if (a.id == id) return a;
    }
    return null;
  }
}

/// Circular pinball-style bumper mid-air.
class BumpCircle {
  const BumpCircle({
    required this.center,
    this.radius = 24.0,
    this.restitution = 0.88,
    this.label = 'Bumper',
  });

  final Offset center;
  final double radius;
  final double restitution;
  final String label;
}

/// Mid-air golden coin ring that rewards bonus coins once when threaded.
class CoinRing {
  const CoinRing({
    required this.center,
    this.radius = 28.0,
    this.coins = 3,
  });

  final Offset center;
  final double radius;
  final int coins;
}

/// Pouring drops onto this waterwheel spins it and unlocks sealed lids/gates.
class Waterwheel {
  const Waterwheel({
    required this.center,
    this.radius = 30.0,
    this.requiredDrops = 24,
  });

  final Offset center;
  final double radius;
  final int requiredDrops;
}

/// Animated moving photobomber (cat or seagull) patrolling across a lane.
class MovingBlocker {
  const MovingBlocker({
    required this.minX,
    required this.maxX,
    required this.y,
    this.width = 48.0,
    this.speed = 115.0,
    this.kind = 'cat',
  });

  final double minX;
  final double maxX;
  final double y;
  final double width;
  final double speed;
  final String kind;
}

/// Pair of linked mid-air portals teleporting drops cleanly across walls.
class PortalPair {
  const PortalPair({
    required this.entry,
    required this.exit,
    this.radius = 24.0,
    this.exitAngleDeg = -35.0,
  });

  final Offset entry;
  final Offset exit;
  final double radius;
  final double exitAngleDeg;
}

/// Localized spinning air turbine / vent pushing passing drops.
class AirVent {
  const AirVent({
    required this.center,
    this.radius = 52.0,
    this.forceX = 0.0,
    this.forceY = -620.0,
  });

  final Offset center;
  final double radius;
  final double forceX;
  final double forceY;
}

/// Zero-G gravitational magnetic orb bending particle trajectories around itself.
class GravityOrb {
  const GravityOrb({
    required this.center,
    this.radius = 92.0,
    this.strength = 460.0,
  });

  final Offset center;
  final double radius;
  final double strength;
}

/// Melt/shatterable ice cube barrier broken by warm droplets.
class IceBlock {
  const IceBlock({
    required this.rect,
    this.maxHp = 14,
  });

  final Rect rect;
  final int maxHp;
}

/// Drifting soap bubble that pops for bonus coins when touched.
class SoapBubble {
  const SoapBubble({
    required this.startCenter,
    this.radius = 22.0,
    this.coins = 2,
  });

  final Offset startCenter;
  final double radius;
  final int coins;
}

/// Brass weathervane spinner that inverts global wind direction when splashed.
class WindVane {
  const WindVane({
    required this.center,
    this.radius = 24.0,
  });

  final Offset center;
  final double radius;
}

/// Absorbent hanging sponge that soaks stray drops until saturated, then drips.
class SpongePad {
  const SpongePad({
    required this.rect,
    this.capacity = 14,
  });

  final Rect rect;
  final int capacity;
}

/// Springy pad that reflects droplets with energy gain (default ×1.15).
class BouncePad {
  const BouncePad({
    required this.center,
    this.radius = 28.0,
    this.energy = 1.15,
  });

  final Offset center;
  final double radius;
  final double energy;
}

/// Prism that splits one droplet into three with ±spreadDeg fan.
class SplitterPrism {
  const SplitterPrism({
    required this.center,
    this.radius = 22.0,
    this.spreadDeg = 12.0,
  });

  final Offset center;
  final double radius;
  final double spreadDeg;
}

/// Circular zone that multiplies droplet velocity while inside.
class SlowMoBubbleZone {
  const SlowMoBubbleZone({
    required this.center,
    this.radius = 70.0,
    this.velocityScale = 0.45,
  });

  final Offset center;
  final double radius;
  final double velocityScale;
}

/// Floor switch that opens a gate segment and/or lid after [requiredDrops].
class PressureSwitchGate {
  const PressureSwitchGate({
    required this.switchRect,
    this.requiredDrops = 8,
    this.gate,
    this.resetSec,
    this.opensLid = false,
  });

  final Rect switchRect;
  final int requiredDrops;
  final BounceSurface? gate;
  final double? resetSec;
  final bool opensLid;
}

/// Rotating segment deflector around a pivot.
class RotatingPaddle {
  const RotatingPaddle({
    required this.pivot,
    this.length = 90.0,
    this.angularSpeed = 1.4,
    this.startAngleDeg = 0.0,
    this.restitution = 0.82,
  });

  final Offset pivot;
  final double length;
  final double angularSpeed;
  final double startAngleDeg;
  final double restitution;
}

/// Rectangular zone that reverses gravity while a droplet is inside.
class GravityFlipStrip {
  const GravityFlipStrip({
    required this.rect,
  });

  final Rect rect;
}

/// Strong directional wind box (unlike radial [AirVent]s).
class WindTunnel {
  const WindTunnel({
    required this.rect,
    this.forceX = 520.0,
    this.forceY = 0.0,
  });

  final Rect rect;
  final double forceX;
  final double forceY;
}

/// Interactive Box2D rigid-body prop kinds simulated by forge2d.
enum PhysicsPropKind { rubberDuck, cup, beachBall, seesaw }

/// Placement specification for a live Box2D rigid-body prop in a stage.
class PhysicsPropSpec {
  const PhysicsPropSpec({
    required this.kind,
    required this.center,
    this.halfWidth = 14.0,
    this.halfHeight = 16.0,
    this.radius = 16.0,
    this.angle = 0.0,
  });

  final PhysicsPropKind kind;
  final Offset center;
  final double halfWidth;
  final double halfHeight;
  final double radius;
  final double angle;
}

/// Optional challenge modifiers ("Heat Cards") granting +30% coin bonus.
enum ChallengeModifier {
  foggyMirror('fog', 'Blindfold Fog', 'Target fades behind mist; watch ripples!'),
  microTarget('micro', 'Micro Target', 'Shrinks target width by 30%.'),
  monsoon('monsoon', 'Gust Storm', 'Doubles wind drift and frequent shifts.'),
  heavyGravity('heavy', '2x Heavy Drop', 'Stronger gravity pulls arcs down fast.');

  const ChallengeModifier(this.id, this.title, this.description);
  final String id;
  final String title;
  final String description;

  static ChallengeModifier? fromId(String? id) {
    for (final m in ChallengeModifier.values) {
      if (m.id == id) return m;
    }
    return null;
  }
}

/// Quick-swap saved cosmetic preset.
class LoadoutPreset {
  const LoadoutPreset({
    required this.name,
    required this.hat,
    required this.stream,
    required this.pet,
    required this.theme,
  });

  final String name;
  final CharacterHat hat;
  final StreamStyle stream;
  final CompanionPet pet;
  final BathroomTheme theme;

  Map<String, dynamic> toJson() => {
        'name': name,
        'hat': hat.id,
        'stream': stream.id,
        'pet': pet.id,
        'theme': theme.id,
      };

  static LoadoutPreset? fromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;
    return LoadoutPreset(
      name: (raw['name'] as String?) ?? 'Kit',
      hat: CharacterHat.fromId(raw['hat'] as String?),
      stream: StreamStyle.fromId(raw['stream'] as String?),
      pet: CompanionPet.fromId(raw['pet'] as String?),
      theme: BathroomTheme.fromId(raw['theme'] as String?),
    );
  }
}

/// App-wide Material theme mode (separate from in-game [BathroomTheme]).
enum AppUiThemeMode {
  system('system', 'System'),
  light('light', 'Light'),
  dark('dark', 'Dark');

  const AppUiThemeMode(this.id, this.label);
  final String id;
  final String label;

  static AppUiThemeMode fromId(String? id) => AppUiThemeMode.values.firstWhere(
        (m) => m.id == id,
        orElse: () => AppUiThemeMode.system,
      );
}

/// Player-selectable (or auto) graphics tier for budget devices.
enum GraphicsQuality {
  auto('auto', 'Auto'),
  low('low', 'Low'),
  medium('medium', 'Medium'),
  high('high', 'High');

  const GraphicsQuality(this.id, this.label);
  final String id;
  final String label;

  static GraphicsQuality fromId(String? id) =>
      GraphicsQuality.values.firstWhere(
        (q) => q.id == id,
        orElse: () => GraphicsQuality.auto,
      );
}

/// Consumable gameplay supply boosts purchasable with earned coins.
enum SupplyKind {
  extraTime(
    id: 'extra_time',
    title: 'Extra Time',
    shortLabel: '+Time',
    description: 'Adds +40% Focus immediately mid-round.',
  ),
  extraChance(
    id: 'extra_chance',
    title: 'Extra Chance',
    shortLabel: '+1 Life',
    description: 'Grants +1 Heart or continues a failed run.',
  ),
  steadyHand(
    id: 'steady_hand',
    title: 'Steady Aim',
    shortLabel: 'Steady',
    description: 'Cuts aim wobble & stream spray by 50% for the round.',
  ),
  reserveTank(
    id: 'reserve_tank',
    title: 'Reserve Tank',
    shortLabel: '+Tank',
    description: 'Refills +30% tank capacity mid-round for calibration.',
  );

  const SupplyKind({
    required this.id,
    required this.title,
    required this.shortLabel,
    required this.description,
  });

  final String id;
  final String title;
  final String shortLabel;
  final String description;

  int get cost => EconomyConfig.supplyCostById(id);
  int get maxStock => EconomyConfig.supplyMaxStockById(id);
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
    this.bumpers = const [],
    this.coinRings = const [],
    this.waterwheel,
    this.movingBlocker,
    this.secondaryTargetX,
    this.secondaryTargetRimY,
    this.secondaryTargetHalfWidth = 36.0,
    this.secondaryTargetKind,
    this.fragileSplashBack = false,
    this.hasSteamUpdraft = false,
    this.portals = const [],
    this.airVents = const [],
    this.gravityOrbs = const [],
    this.iceBlocks = const [],
    this.soapBubbles = const [],
    this.windVane,
    this.spongePad,
    this.bouncePads = const [],
    this.splitterPrisms = const [],
    this.slowMoZones = const [],
    this.pressureSwitches = const [],
    this.rotatingPaddles = const [],
    this.gravityFlipStrips = const [],
    this.windTunnels = const [],
    this.isSensorBoss = false,
    this.sensorCenter,
    this.isCarouselBoss = false,
    this.physicsProps = const [],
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
  final List<BumpCircle> bumpers;
  final List<CoinRing> coinRings;
  final Waterwheel? waterwheel;
  final MovingBlocker? movingBlocker;
  final double? secondaryTargetX;
  final double? secondaryTargetRimY;
  final double secondaryTargetHalfWidth;
  final TargetKind? secondaryTargetKind;
  final bool fragileSplashBack;
  final bool hasSteamUpdraft;
  final List<PortalPair> portals;
  final List<AirVent> airVents;
  final List<GravityOrb> gravityOrbs;
  final List<IceBlock> iceBlocks;
  final List<SoapBubble> soapBubbles;
  final WindVane? windVane;
  final SpongePad? spongePad;
  final List<BouncePad> bouncePads;
  final List<SplitterPrism> splitterPrisms;
  final List<SlowMoBubbleZone> slowMoZones;
  final List<PressureSwitchGate> pressureSwitches;
  final List<RotatingPaddle> rotatingPaddles;
  final List<GravityFlipStrip> gravityFlipStrips;
  final List<WindTunnel> windTunnels;
  final bool isSensorBoss;
  final Offset? sensorCenter;
  final bool isCarouselBoss;
  final List<PhysicsPropSpec> physicsProps;
  final String? hint;

  bool get hasDualTarget =>
      secondaryTargetX != null && secondaryTargetRimY != null;

  bool get hasLiftableLid =>
      targetKind == TargetKind.toilet ||
      targetKind == TargetKind.goldenThrone ||
      startsWithLidClosed ||
      isSensorBoss;

  /// Shallow copy for assist / sandbox overlays — does not mutate catalog entries.
  LevelConfig copyWith({
    PhysicsParams? physics,
    double? bowlHalfWidth,
    double? patienceDrainPerSec,
    int? maxMessDrops,
    double? secondaryTargetHalfWidth,
    String? hint,
  }) {
    return LevelConfig(
      index: index,
      title: title,
      subtitle: subtitle,
      physics: physics ?? this.physics,
      scene: scene,
      targetKind: targetKind,
      outfit: outfit,
      stance: stance,
      toiletX: toiletX,
      bowlRimY: bowlRimY,
      bowlHalfWidth: bowlHalfWidth ?? this.bowlHalfWidth,
      startsWithLidClosed: startsWithLidClosed,
      patienceDrainPerSec: patienceDrainPerSec ?? this.patienceDrainPerSec,
      bladderCapacity: bladderCapacity,
      maxMessDrops: maxMessDrops ?? this.maxMessDrops,
      targetBowlDrops: targetBowlDrops,
      toiletBobAmplitude: toiletBobAmplitude,
      toiletBobSpeed: toiletBobSpeed,
      toiletSlideAmplitude: toiletSlideAmplitude,
      toiletSlideSpeed: toiletSlideSpeed,
      surgeIntervalSec: surgeIntervalSec,
      deflectors: deflectors,
      bumpers: bumpers,
      coinRings: coinRings,
      waterwheel: waterwheel,
      movingBlocker: movingBlocker,
      secondaryTargetX: secondaryTargetX,
      secondaryTargetRimY: secondaryTargetRimY,
      secondaryTargetHalfWidth:
          secondaryTargetHalfWidth ?? this.secondaryTargetHalfWidth,
      secondaryTargetKind: secondaryTargetKind,
      fragileSplashBack: fragileSplashBack,
      hasSteamUpdraft: hasSteamUpdraft,
      portals: portals,
      airVents: airVents,
      gravityOrbs: gravityOrbs,
      iceBlocks: iceBlocks,
      soapBubbles: soapBubbles,
      windVane: windVane,
      spongePad: spongePad,
      bouncePads: bouncePads,
      splitterPrisms: splitterPrisms,
      slowMoZones: slowMoZones,
      pressureSwitches: pressureSwitches,
      rotatingPaddles: rotatingPaddles,
      gravityFlipStrips: gravityFlipStrips,
      windTunnels: windTunnels,
      isSensorBoss: isSensorBoss,
      sensorCenter: sensorCenter,
      isCarouselBoss: isCarouselBoss,
      physicsProps: physicsProps,
      hint: hint ?? this.hint,
    );
  }
}

enum GameMode {
  campaignSingle,
  classicSurvival,
  endless,
  sandbox,
  stealth,
  blitz,
  daily,
  partyPass,
  burstPuzzle,
  splitDuel,
  bossRush,
  gauntlet,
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
  wokeSleeper,
  blitzTimeUp,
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
  bumperHit,
  coinPickup,
  wheelSpun,
  stealthQuiet,
  sleeperWoke,
  blockerHit,
  portalWarp,
  iceCrack,
  bubblePop,
  sensorZap,
  spongeSquish,
  fanWhoosh,
  mopSwipe,
  quipRelief,
  quipWoah,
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
    this.owner = 1,
    this.fillWeight = 1.0,
  });

  double x;
  double y;
  double vx;
  double vy;
  double radius;
  int emissionId;
  int seq;
  int owner;
  /// Fraction of bowl progress this droplet may grant (splitter children share 1.0).
  double fillWeight;
  bool bounced = false;
  bool teleported = false;
  bool alive = true;

  /// Reinitialize a pooled particle for a fresh emission.
  void reset({
    required double x,
    required double y,
    required double vx,
    required double vy,
    required double radius,
    required int emissionId,
    required int seq,
    int owner = 1,
    double fillWeight = 1.0,
  }) {
    this.x = x;
    this.y = y;
    this.vx = vx;
    this.vy = vy;
    this.radius = radius;
    this.emissionId = emissionId;
    this.seq = seq;
    this.owner = owner;
    this.fillWeight = fillWeight;
    bounced = false;
    teleported = false;
    alive = true;
  }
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

enum CalloutId {
  extraTime,
  reserveTank,
  steadyAim,
  shatter,
  bubblePop, // uses count
  windFlipped,
  spongeSaturated,
  sensorStunned,
  coins, // uses count
  knock,
  lockOpened,
  meow,
  squawk,
  soapDecoy,
  bankBullseye,
  stealthSilent,
  steamBullseye,
  bullseye,
  bankShot,
}

class FloatingCallout {
  FloatingCallout({
    required this.x,
    required this.y,
    required this.id,
    required this.color,
    this.count,
    this.life = 1.0,
  });

  double x;
  double y;
  final CalloutId id;
  final int? count;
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

class ReplayFrame {
  const ReplayFrame({
    required this.angleDeg,
    required this.aimForce,
    required this.particles,
    required this.bowlFill,
    required this.secondaryFill,
  });

  final double angleDeg;
  final double aimForce;
  final List<Offset> particles;
  final double bowlFill;
  final double secondaryFill;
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
    this.stealthNoise = 0.0,
    this.blitzCleared = 0,
    this.wasBankWin = false,
    this.bankedHits = 0,
    this.bumperHits = 0,
    this.normalHits = 0,
    this.bullseyeHits = 0,
    this.rimHits = 0,
    this.messHits = 0,
    this.closedLidHits = 0,
    this.coinRingsCollected = 0,
    this.newlyUnlockedAchievements = const [],
    this.replayFrames = const [],
    this.partySummary,
    this.assistUsed = false,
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
  final double stealthNoise;
  final int blitzCleared;
  final bool wasBankWin;
  final int bankedHits;
  final int bumperHits;
  final int normalHits;
  final int bullseyeHits;
  final int rimHits;
  final int messHits;
  final int closedLidHits;
  final int coinRingsCollected;
  final List<AchievementId> newlyUnlockedAchievements;
  final List<ReplayFrame> replayFrames;
  final String? partySummary;

  /// True when Relaxed play assist was active for this clear.
  final bool assistUsed;

  LevelResult copyWith({
    int? coinsEarned,
    double? stealthNoise,
    int? blitzCleared,
    List<AchievementId>? newlyUnlockedAchievements,
    String? partySummary,
    int? stars,
    bool? assistUsed,
    int? coinRingsCollected,
  }) {
    return LevelResult(
      levelIndex: levelIndex,
      stars: stars ?? this.stars,
      accuracy: accuracy,
      messPercent: messPercent,
      elapsedSec: elapsedSec,
      score: score,
      maxCombo: maxCombo,
      bullseyeRatio: bullseyeRatio,
      coinsEarned: coinsEarned ?? this.coinsEarned,
      stealthNoise: stealthNoise ?? this.stealthNoise,
      blitzCleared: blitzCleared ?? this.blitzCleared,
      wasBankWin: wasBankWin,
      bankedHits: bankedHits,
      bumperHits: bumperHits,
      normalHits: normalHits,
      bullseyeHits: bullseyeHits,
      rimHits: rimHits,
      messHits: messHits,
      closedLidHits: closedLidHits,
      coinRingsCollected: coinRingsCollected ?? this.coinRingsCollected,
      newlyUnlockedAchievements:
          newlyUnlockedAchievements ?? this.newlyUnlockedAchievements,
      replayFrames: replayFrames,
      partySummary: partySummary ?? this.partySummary,
      assistUsed: assistUsed ?? this.assistUsed,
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
    this.rememberLastAim = true,
    this.touchAnywhereAim = true,
    this.pressureFlowEnabled = true,
    this.autoAdvance = false,
    this.dailyCompletedDate,
    this.blitzBestCount = 0,
    this.equippedHat = CharacterHat.stageDefault,
    this.equippedStream = StreamStyle.classic,
    this.equippedPet = CompanionPet.none,
    this.unlockedHats = const {CharacterHat.stageDefault},
    this.unlockedStreams = const {StreamStyle.classic},
    this.unlockedPets = const {CompanionPet.none},
    this.unlockedThemes = const {
      BathroomTheme.autoChapter,
      BathroomTheme.sunnyLoft,
      BathroomTheme.zenSpa,
      BathroomTheme.retroDiner,
      BathroomTheme.midnightGlow,
    },
    this.earnedAchievements = const {},
    this.lastAimByLevel = const {},
    this.bestArcByLevel = const {},
    this.realClockSky = false,
    this.allowPortrait = false,
    this.dailyStreakCount = 0,
    this.lastDailyStreakDate,
    this.bossRushBest = 0,
    this.gauntletBestDepth = 0,
    this.weeklyGauntletBestDepth = 0,
    this.weeklyGauntletWeekKey,
    this.hitsByTarget = const {},
    this.loadouts = const [],
    this.activeModifiers = const {},
    this.joystickAim = false,
    this.dailyScratchDate,
    this.customStreamColorValue = 0xFF38BDF8,
    this.graphicsQuality = GraphicsQuality.auto,
    this.uiThemeMode = AppUiThemeMode.system,
    this.localeCode,
    this.claimedChapterChests = const {},
    this.leftHanded = false,
    this.hudScale = 1.0,
    this.seenGadgetTips = const {},
    this.aimScheme = AimScheme.slingshot,
    this.aimSnap = true,
    this.aimSensitivity = 1.0,
    this.aimSmoothing = 0.35,
    this.assistMode = false,
    this.colorMode = ColorMode.normal,
    this.highContrastHud = false,
    this.hapticIntensity = HapticIntensity.normal,
    this.displayName = 'Player',
    this.totalPlaySeconds = 0,
    this.joinedAtMs,
    this.dailyHistory = const [],
    this.analyticsConsent = false,
    this.masterVolume = 1.0,
    this.musicVolume = 1.0,
    this.sfxVolume = 1.0,
    this.ambienceVolume = 1.0,
    this.onboardingVersion = 0,
    this.onboardingStep = 0,
    this.playerXp = 0,
    this.dailyMissionsJson = const [],
    this.weeklyMissionsJson = const [],
    this.missionsDayKey,
    this.missionsWeekKey,
    this.missionRerollDayKey,
    this.missionRerollSalt = 0,
    this.loginLastClaimDayKey,
    this.loginCycleIndex = 0,
    this.loginStreak = 0,
    this.loginFreezeCharges = 0,
    this.sideQuestMedals = const {},
    this.notificationsEnabled = false,
    this.notificationHour = 18,
    this.notificationMinute = 0,
    this.ghostTapesByLevel = const {},
    this.bestTimeByLevel = const {},
    this.timeAttackMedalByLevel = const {},
    this.challengeHistoryJson = const [],
    this.studioLevelsJson = const [],
    this.removeAds = false,
    this.starterPackPurchased = false,
    this.starterPackOfferedAtMs,
    this.adSessionIndex = 0,
    this.lastInterstitialAtMs = 0,
    this.interstitialAdsToday = 0,
    this.interstitialDayKey,
    this.freeCoinsAdsToday = 0,
    this.freeCoinsDayKey,
    this.lastFreeCoinsAtMs = 0,
    this.umpConsentStatus = 'unknown',
    this.updatedAtMs = 0,
    this.cloudBackupDismissed = false,
    this.dailyBestScore = 0,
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
      touchAnywhereAim: false,
      joystickAim: false,
      aimScheme: AimScheme.slingshot,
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
  final bool rememberLastAim;
  final bool touchAnywhereAim;
  final bool pressureFlowEnabled;
  final bool autoAdvance;
  final String? dailyCompletedDate;
  final int blitzBestCount;
  final CharacterHat equippedHat;
  final StreamStyle equippedStream;
  final CompanionPet equippedPet;
  final Set<CharacterHat> unlockedHats;
  final Set<StreamStyle> unlockedStreams;
  final Set<CompanionPet> unlockedPets;
  final Set<BathroomTheme> unlockedThemes;
  final Set<AchievementId> earnedAchievements;
  final Map<int, List<double>> lastAimByLevel;
  final Map<int, List<List<double>>> bestArcByLevel;
  final bool realClockSky;
  final bool allowPortrait;
  final int dailyStreakCount;
  final String? lastDailyStreakDate;
  final int bossRushBest;
  /// Best rounds cleared in a classic Gauntlet run.
  final int gauntletBestDepth;
  /// Best rounds cleared in the current ISO-week Gauntlet.
  final int weeklyGauntletBestDepth;
  /// ISO week key (`2026-W12`) for [weeklyGauntletBestDepth].
  final String? weeklyGauntletWeekKey;
  final Map<String, int> hitsByTarget;
  final List<LoadoutPreset> loadouts;
  final Set<ChallengeModifier> activeModifiers;
  final bool joystickAim;
  final String? dailyScratchDate;
  final int customStreamColorValue;
  final GraphicsQuality graphicsQuality;
  final AppUiThemeMode uiThemeMode;
  final String? localeCode;

  /// Claimed chapter chest keys (`"$chapterIndex:$threshold"`), e.g. `"0:9"`.
  final Set<String> claimedChapterChests;

  /// Mirrors bottom HUD clusters (meters ↔ FLOW) for left-handed play.
  final bool leftHanded;

  /// Scales in-game HUD chrome (0.8–1.3). Default 1.0.
  final double hudScale;

  /// Dismissed first-time gadget tip ids (portal, mirror, ice, …).
  final Set<String> seenGadgetTips;

  /// Primary aiming control scheme (new installs default to slingshot).
  final AimScheme aimScheme;

  /// Soft angle detent at 0° / 45° while aiming.
  final bool aimSnap;

  /// Multiplier for joystick / keyboard / tilt aim deltas (0.5–2.0).
  final double aimSensitivity;

  /// Low-pass factor for analog aim (0 = raw, 1 = heavy smoothing).
  final double aimSmoothing;

  /// Relaxed play assist (patience / target / mess forgiveness).
  final bool assistMode;

  /// Color-blind-safe stream/target remapping.
  final ColorMode colorMode;

  /// Stronger HUD borders and ink for contrast.
  final bool highContrastHud;

  /// Graduated haptic strength (off disables engine UI haptics).
  final HapticIntensity hapticIntensity;

  /// Local display name shown on Profile (1–16 chars).
  final String displayName;

  /// Lifetime seconds spent in GameScreen rounds.
  final int totalPlaySeconds;

  /// Epoch ms when the save was first created (join date).
  final int? joinedAtMs;

  /// Compact capped YYYY-M-D keys for daily activity (max 56).
  final List<String> dailyHistory;

  /// Analytics opt-in (stored now; wired later).
  final bool analyticsConsent;

  /// Master / Music / SFX / Ambience volumes (0–1). Music/ambience wired later.
  final double masterVolume;
  final double musicVolume;
  final double sfxVolume;
  final double ambienceVolume;

  /// Completed onboarding script version (0 = not finished).
  final int onboardingVersion;

  /// Resume index within the current onboarding script.
  final int onboardingStep;

  /// Lifetime XP toward player level (derived via XpCurve).
  final int playerXp;

  /// Serialized daily mission maps.
  final List<Map<String, dynamic>> dailyMissionsJson;

  /// Serialized weekly mission maps.
  final List<Map<String, dynamic>> weeklyMissionsJson;

  final String? missionsDayKey;
  final String? missionsWeekKey;
  final String? missionRerollDayKey;
  final int missionRerollSalt;

  final String? loginLastClaimDayKey;
  final int loginCycleIndex;
  final int loginStreak;
  final int loginFreezeCharges;

  /// Earned side-quest medal ids (`sq_<level>_<kind>`).
  final Set<String> sideQuestMedals;

  final bool notificationsEnabled;
  final int notificationHour;
  final int notificationMinute;

  /// Compact Base64url ghost input tapes keyed by stage index (≤2 KB each).
  final Map<int, String> ghostTapesByLevel;

  /// Best Time Attack clear times (seconds) keyed by stage index.
  final Map<int, double> bestTimeByLevel;

  /// Time Attack medal tier per stage: 0 none, 1 bronze, 2 silver, 3 gold.
  final Map<int, int> timeAttackMedalByLevel;

  /// Last ≤20 Challenge-a-Friend history maps (`ChallengeHistoryEntry.toJson`).
  final List<Map<String, dynamic>> challengeHistoryJson;

  /// Level Studio "My Levels" slots (≤30 maps from `StudioLevel.toJson`).
  final List<Map<String, dynamic>> studioLevelsJson;

  /// Remove Ads IAP entitlement (interstitials/banners off; rewarded stays optional).
  final bool removeAds;

  final bool starterPackPurchased;
  final int? starterPackOfferedAtMs;

  /// Increments once per cold start after the first; 0 = first session.
  final int adSessionIndex;

  final int lastInterstitialAtMs;
  final int interstitialAdsToday;
  final String? interstitialDayKey;
  final int freeCoinsAdsToday;
  final String? freeCoinsDayKey;
  final int lastFreeCoinsAtMs;

  /// UMP / privacy consent placeholder: unknown | required | obtained | notRequired.
  final String umpConsentStatus;

  /// Wall-clock ms for cloud conflict (coins/supplies follow the later device).
  final int updatedAtMs;

  /// Player dismissed the "Sign in to back up" card.
  final bool cloudBackupDismissed;

  /// Best Daily Challenge score submitted this device (for PGS).
  final int dailyBestScore;

  static const _unset = Object();
  static const int dailyHistoryCap = 56;
  static const int displayNameMaxLen = 16;

  int get totalStars =>
      starsByLevel.values.fold<int>(0, (sum, value) => sum + value);

  int stockOf(SupplyKind kind) => supplies[kind] ?? 0;

  int get totalSupplyCount =>
      supplies.values.fold<int>(0, (sum, value) => sum + value);

  String masteryRankFor(TargetKind kind) {
    final hits = hitsByTarget[kind.name] ?? 0;
    if (hits >= 500) return 'Gold';
    if (hits >= 200) return 'Silver';
    if (hits >= 50) return 'Bronze';
    return 'Rookie';
  }

  /// Hits needed to reach the next mastery rank (0 at Gold).
  int hitsToNextMastery(TargetKind kind) {
    final hits = hitsByTarget[kind.name] ?? 0;
    if (hits < 50) return 50 - hits;
    if (hits < 200) return 200 - hits;
    if (hits < 500) return 500 - hits;
    return 0;
  }

  /// Progress 0–1 within the current mastery band (1.0 at Gold).
  double masteryProgress(TargetKind kind) {
    final hits = hitsByTarget[kind.name] ?? 0;
    if (hits >= 500) return 1.0;
    if (hits >= 200) return (hits - 200) / 300.0;
    if (hits >= 50) return (hits - 50) / 150.0;
    return hits / 50.0;
  }

  /// Sanitize display name to 1–16 trimmed characters.
  static String sanitizeDisplayName(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return 'Player';
    return t.length <= displayNameMaxLen
        ? t
        : t.substring(0, displayNameMaxLen);
  }

  /// Append a daily key and cap history length.
  PlayerProgress withDailyHistoryDate(String dateKey) {
    if (dailyHistory.contains(dateKey)) return this;
    final next = [...dailyHistory, dateKey];
    if (next.length > dailyHistoryCap) {
      next.removeRange(0, next.length - dailyHistoryCap);
    }
    return copyWith(dailyHistory: next);
  }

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
    bool? rememberLastAim,
    bool? touchAnywhereAim,
    bool? pressureFlowEnabled,
    bool? autoAdvance,
    String? dailyCompletedDate,
    int? blitzBestCount,
    CharacterHat? equippedHat,
    StreamStyle? equippedStream,
    CompanionPet? equippedPet,
    Set<CharacterHat>? unlockedHats,
    Set<StreamStyle>? unlockedStreams,
    Set<CompanionPet>? unlockedPets,
    Set<BathroomTheme>? unlockedThemes,
    Set<AchievementId>? earnedAchievements,
    Map<int, List<double>>? lastAimByLevel,
    Map<int, List<List<double>>>? bestArcByLevel,
    bool? realClockSky,
    bool? allowPortrait,
    int? dailyStreakCount,
    String? lastDailyStreakDate,
    int? bossRushBest,
    int? gauntletBestDepth,
    int? weeklyGauntletBestDepth,
    Object? weeklyGauntletWeekKey = _unset,
    Map<String, int>? hitsByTarget,
    List<LoadoutPreset>? loadouts,
    Set<ChallengeModifier>? activeModifiers,
    bool? joystickAim,
    String? dailyScratchDate,
    int? customStreamColorValue,
    GraphicsQuality? graphicsQuality,
    AppUiThemeMode? uiThemeMode,
    Object? localeCode = _unset,
    Set<String>? claimedChapterChests,
    bool? leftHanded,
    double? hudScale,
    Set<String>? seenGadgetTips,
    AimScheme? aimScheme,
    bool? aimSnap,
    double? aimSensitivity,
    double? aimSmoothing,
    bool? assistMode,
    ColorMode? colorMode,
    bool? highContrastHud,
    HapticIntensity? hapticIntensity,
    String? displayName,
    int? totalPlaySeconds,
    Object? joinedAtMs = _unset,
    List<String>? dailyHistory,
    bool? analyticsConsent,
    double? masterVolume,
    double? musicVolume,
    double? sfxVolume,
    double? ambienceVolume,
    int? onboardingVersion,
    int? onboardingStep,
    int? playerXp,
    List<Map<String, dynamic>>? dailyMissionsJson,
    List<Map<String, dynamic>>? weeklyMissionsJson,
    Object? missionsDayKey = _unset,
    Object? missionsWeekKey = _unset,
    Object? missionRerollDayKey = _unset,
    int? missionRerollSalt,
    Object? loginLastClaimDayKey = _unset,
    int? loginCycleIndex,
    int? loginStreak,
    int? loginFreezeCharges,
    Set<String>? sideQuestMedals,
    bool? notificationsEnabled,
    int? notificationHour,
    int? notificationMinute,
    Map<int, String>? ghostTapesByLevel,
    Map<int, double>? bestTimeByLevel,
    Map<int, int>? timeAttackMedalByLevel,
    List<Map<String, dynamic>>? challengeHistoryJson,
    List<Map<String, dynamic>>? studioLevelsJson,
    bool? removeAds,
    bool? starterPackPurchased,
    Object? starterPackOfferedAtMs = _unset,
    int? adSessionIndex,
    int? lastInterstitialAtMs,
    int? interstitialAdsToday,
    Object? interstitialDayKey = _unset,
    int? freeCoinsAdsToday,
    Object? freeCoinsDayKey = _unset,
    int? lastFreeCoinsAtMs,
    String? umpConsentStatus,
    int? updatedAtMs,
    bool? cloudBackupDismissed,
    int? dailyBestScore,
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
      rememberLastAim: rememberLastAim ?? this.rememberLastAim,
      touchAnywhereAim: touchAnywhereAim ?? this.touchAnywhereAim,
      pressureFlowEnabled: pressureFlowEnabled ?? this.pressureFlowEnabled,
      autoAdvance: autoAdvance ?? this.autoAdvance,
      dailyCompletedDate: dailyCompletedDate ?? this.dailyCompletedDate,
      blitzBestCount: blitzBestCount ?? this.blitzBestCount,
      equippedHat: equippedHat ?? this.equippedHat,
      equippedStream: equippedStream ?? this.equippedStream,
      equippedPet: equippedPet ?? this.equippedPet,
      unlockedHats: unlockedHats ?? this.unlockedHats,
      unlockedStreams: unlockedStreams ?? this.unlockedStreams,
      unlockedPets: unlockedPets ?? this.unlockedPets,
      unlockedThemes: unlockedThemes ?? this.unlockedThemes,
      earnedAchievements: earnedAchievements ?? this.earnedAchievements,
      lastAimByLevel: lastAimByLevel ?? this.lastAimByLevel,
      bestArcByLevel: bestArcByLevel ?? this.bestArcByLevel,
      realClockSky: realClockSky ?? this.realClockSky,
      allowPortrait: allowPortrait ?? this.allowPortrait,
      dailyStreakCount: dailyStreakCount ?? this.dailyStreakCount,
      lastDailyStreakDate: lastDailyStreakDate ?? this.lastDailyStreakDate,
      bossRushBest: bossRushBest ?? this.bossRushBest,
      gauntletBestDepth: gauntletBestDepth ?? this.gauntletBestDepth,
      weeklyGauntletBestDepth:
          weeklyGauntletBestDepth ?? this.weeklyGauntletBestDepth,
      weeklyGauntletWeekKey: identical(weeklyGauntletWeekKey, _unset)
          ? this.weeklyGauntletWeekKey
          : weeklyGauntletWeekKey as String?,
      hitsByTarget: hitsByTarget ?? this.hitsByTarget,
      loadouts: loadouts ?? this.loadouts,
      activeModifiers: activeModifiers ?? this.activeModifiers,
      joystickAim: joystickAim ?? this.joystickAim,
      dailyScratchDate: dailyScratchDate ?? this.dailyScratchDate,
      customStreamColorValue:
          customStreamColorValue ?? this.customStreamColorValue,
      graphicsQuality: graphicsQuality ?? this.graphicsQuality,
      uiThemeMode: uiThemeMode ?? this.uiThemeMode,
      localeCode: identical(localeCode, _unset)
          ? this.localeCode
          : localeCode as String?,
      claimedChapterChests:
          claimedChapterChests ?? this.claimedChapterChests,
      leftHanded: leftHanded ?? this.leftHanded,
      hudScale: hudScale ?? this.hudScale,
      seenGadgetTips: seenGadgetTips ?? this.seenGadgetTips,
      aimScheme: aimScheme ?? this.aimScheme,
      aimSnap: aimSnap ?? this.aimSnap,
      aimSensitivity: aimSensitivity ?? this.aimSensitivity,
      aimSmoothing: aimSmoothing ?? this.aimSmoothing,
      assistMode: assistMode ?? this.assistMode,
      colorMode: colorMode ?? this.colorMode,
      highContrastHud: highContrastHud ?? this.highContrastHud,
      hapticIntensity: hapticIntensity ?? this.hapticIntensity,
      displayName: displayName ?? this.displayName,
      totalPlaySeconds: totalPlaySeconds ?? this.totalPlaySeconds,
      joinedAtMs: identical(joinedAtMs, _unset)
          ? this.joinedAtMs
          : joinedAtMs as int?,
      dailyHistory: dailyHistory ?? this.dailyHistory,
      analyticsConsent: analyticsConsent ?? this.analyticsConsent,
      masterVolume: masterVolume ?? this.masterVolume,
      musicVolume: musicVolume ?? this.musicVolume,
      sfxVolume: sfxVolume ?? this.sfxVolume,
      ambienceVolume: ambienceVolume ?? this.ambienceVolume,
      onboardingVersion: onboardingVersion ?? this.onboardingVersion,
      onboardingStep: onboardingStep ?? this.onboardingStep,
      playerXp: playerXp ?? this.playerXp,
      dailyMissionsJson: dailyMissionsJson ?? this.dailyMissionsJson,
      weeklyMissionsJson: weeklyMissionsJson ?? this.weeklyMissionsJson,
      missionsDayKey: identical(missionsDayKey, _unset)
          ? this.missionsDayKey
          : missionsDayKey as String?,
      missionsWeekKey: identical(missionsWeekKey, _unset)
          ? this.missionsWeekKey
          : missionsWeekKey as String?,
      missionRerollDayKey: identical(missionRerollDayKey, _unset)
          ? this.missionRerollDayKey
          : missionRerollDayKey as String?,
      missionRerollSalt: missionRerollSalt ?? this.missionRerollSalt,
      loginLastClaimDayKey: identical(loginLastClaimDayKey, _unset)
          ? this.loginLastClaimDayKey
          : loginLastClaimDayKey as String?,
      loginCycleIndex: loginCycleIndex ?? this.loginCycleIndex,
      loginStreak: loginStreak ?? this.loginStreak,
      loginFreezeCharges: loginFreezeCharges ?? this.loginFreezeCharges,
      sideQuestMedals: sideQuestMedals ?? this.sideQuestMedals,
      notificationsEnabled:
          notificationsEnabled ?? this.notificationsEnabled,
      notificationHour: notificationHour ?? this.notificationHour,
      notificationMinute: notificationMinute ?? this.notificationMinute,
      ghostTapesByLevel: ghostTapesByLevel ?? this.ghostTapesByLevel,
      bestTimeByLevel: bestTimeByLevel ?? this.bestTimeByLevel,
      timeAttackMedalByLevel:
          timeAttackMedalByLevel ?? this.timeAttackMedalByLevel,
      challengeHistoryJson:
          challengeHistoryJson ?? this.challengeHistoryJson,
      studioLevelsJson: studioLevelsJson ?? this.studioLevelsJson,
      removeAds: removeAds ?? this.removeAds,
      starterPackPurchased: starterPackPurchased ?? this.starterPackPurchased,
      starterPackOfferedAtMs: identical(starterPackOfferedAtMs, _unset)
          ? this.starterPackOfferedAtMs
          : starterPackOfferedAtMs as int?,
      adSessionIndex: adSessionIndex ?? this.adSessionIndex,
      lastInterstitialAtMs: lastInterstitialAtMs ?? this.lastInterstitialAtMs,
      interstitialAdsToday: interstitialAdsToday ?? this.interstitialAdsToday,
      interstitialDayKey: identical(interstitialDayKey, _unset)
          ? this.interstitialDayKey
          : interstitialDayKey as String?,
      freeCoinsAdsToday: freeCoinsAdsToday ?? this.freeCoinsAdsToday,
      freeCoinsDayKey: identical(freeCoinsDayKey, _unset)
          ? this.freeCoinsDayKey
          : freeCoinsDayKey as String?,
      lastFreeCoinsAtMs: lastFreeCoinsAtMs ?? this.lastFreeCoinsAtMs,
      umpConsentStatus: umpConsentStatus ?? this.umpConsentStatus,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      cloudBackupDismissed:
          cloudBackupDismissed ?? this.cloudBackupDismissed,
      dailyBestScore: dailyBestScore ?? this.dailyBestScore,
    );
  }
}
