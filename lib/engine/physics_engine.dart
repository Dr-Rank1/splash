import 'dart:math' as math;
import 'dart:ui';

import 'package:fast_noise/fast_noise.dart';

import '../gauntlet/gauntlet_perks.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import 'rigid_prop_world.dart';

/// Fixed logical world coordinates (16:9 aspect).
class WorldMetrics {
  WorldMetrics._();

  static const double width = 1000.0;
  static const double height = 560.0;
  static const double floorY = 470.0;
  static const double backWallX = 965.0;
  static const double leftWallX = 30.0;
  static const double ceilingY = 20.0;
  static const double characterX = 148.0;
  static const double hipPivotX = 152.0;
  static const double hipPivotY = 368.0;
  static const double minAngleDeg = -18.0;
  static const double maxAngleDeg = 74.0;
  static const double minForce = 0.18;
  static const double maxForce = 1.00;
}

/// Deterministic 2D physics simulation supporting distinct stances, targets,
/// bullseye combos, moving obstacles, and consumable supply boosts.
class PhysicsEngine {
  PhysicsEngine({
    required LevelConfig level,
    int? randomSeed,
    math.Random? rng,
    this.stealthMode = false,
    this.splitDuelMode = false,
    this.burstMode = false,
    this.activeModifiers = const {},
    this.gauntletMods = GauntletMods.none,
  })  : _level = level,
        _rng = rng ??
            math.Random(randomSeed ?? (level.index * 997 + 13)),
        _swayNoise = PerlinFractalNoise(
          seed: (randomSeed ?? (level.index * 997 + 13)),
          frequency: 0.9,
          interp: Interp.quintic,
          octaves: 2,
        ),
        _windNoise = PerlinFractalNoise(
          seed: (randomSeed ?? (level.index * 997 + 13)) + 503,
          frequency: 0.45,
          interp: Interp.quintic,
          octaves: 2,
        ),
        currentPhysics = level.physics,
        lidOpen = !level.startsWithLidClosed {
    _initLevelProps(level);
  }

  LevelConfig _level;
  final math.Random _rng;
  final PerlinFractalNoise _swayNoise;
  final PerlinFractalNoise _windNoise;
  final bool stealthMode;
  final bool splitDuelMode;
  final bool burstMode;
  final Set<ChallengeModifier> activeModifiers;
  final GauntletMods gauntletMods;
  bool _comboKeeperArmed = true;
  bool _lastDropUsed = false;
  int _luckySevenCounter = 0;

  LevelConfig get level => _level;
  PhysicsParams currentPhysics;

  double aimAngleDeg = 32.0;
  double aimForce = 0.56;
  double flowPressure = 1.0; // 0.45 soft trickle -> 1.30 turbo
  bool isFlowing = false;
  bool lidOpen;
  bool steadyBoostActive = false;

  // Simultaneous 2P Split Duel (P2 stands on right side at X = 852)
  double p2AngleDeg = 32.0;
  double p2Force = 0.56;
  bool p2Flowing = false;
  double p2Bladder = 1.0;
  double p1DuelFill = 0.0;
  double p2DuelFill = 0.0;
  int? splitDuelWinner;

  // Trick-Burst charging
  bool isChargingBurst = false;
  double burstCharge = 0.0;

  double elapsedSec = 0.0;
  double _surgeTimer = 0.0;
  double _emitAccumulator = 0.0;
  double _p2EmitAccumulator = 0.0;
  double _spongeDripAccumulator = 0.0;
  double _replayAccumulator = 0.0;
  double _flushAnimProgress = 0.0;
  double targetHitPulse = 0.0;
  double blockerCalloutCooldown = 0.0;
  int _emissionId = 0;
  int _seqInEmission = 0;
  bool _wasFlowing = false;

  // Wave 2 gadgets & Boss state
  final Map<int, int> iceBlockHp = {};
  final Set<int> poppedBubbles = {};
  bool draftInverted = false;
  double draftInvertTimer = 0.0;
  double vaneAngle = 0.0;
  int spongeHits = 0;
  int sensorHits = 0;
  double sensorStunTimer = 0.0;
  double _sensorCycleTimer = 0.0;
  int carouselActiveSlot = 0;
  double _carouselTimer = 0.0;
  double fanSfxCooldown = 0.0;
  final Map<int, double> bouncePadPulses = {};
  final List<int> pressureSwitchHits = [];
  final List<bool> pressureSwitchOpen = [];
  final List<double> pressureSwitchResetTimers = [];
  RigidPropWorld? propWorld;

  List<RigidPropSnapshot> get rigidProps =>
      propWorld?.snapshots ?? const [];

  void addSandboxProp(PhysicsPropSpec spec) {
    propWorld ??= RigidPropWorld(
      specs: const [],
      floorY: WorldMetrics.floorY,
      gravityY: 12.5 * currentPhysics.density,
    );
    propWorld!.addProp(spec);
  }

  void dispose() {
    propWorld?.dispose();
    propWorld = null;
  }

  void _initLevelProps(LevelConfig lvl) {
    propWorld?.dispose();
    propWorld = null;
    if (lvl.physicsProps.isNotEmpty) {
      propWorld = RigidPropWorld(
        specs: lvl.physicsProps,
        floorY: WorldMetrics.floorY,
        gravityY: 12.5 * lvl.physics.density,
      );
    }
    iceBlockHp.clear();
    for (var i = 0; i < lvl.iceBlocks.length; i++) {
      iceBlockHp[i] = lvl.iceBlocks[i].maxHp;
    }
    poppedBubbles.clear();
    draftInverted = false;
    draftInvertTimer = 0.0;
    vaneAngle = 0.0;
    spongeHits = 0;
    sensorHits = 0;
    sensorStunTimer = 0.0;
    _sensorCycleTimer = 0.0;
    carouselActiveSlot = 0;
    _carouselTimer = 0.0;
    _spongeDripAccumulator = 0.0;
    isChargingBurst = false;
    burstCharge = 0.0;
    p1DuelFill = 0.0;
    p2DuelFill = 0.0;
    p2Bladder = 1.0;
    p2Flowing = false;
    splitDuelWinner = null;
    bouncePadPulses.clear();
    pressureSwitchHits
      ..clear()
      ..addAll(List<int>.filled(lvl.pressureSwitches.length, 0));
    pressureSwitchOpen
      ..clear()
      ..addAll(List<bool>.filled(lvl.pressureSwitches.length, false));
    pressureSwitchResetTimers
      ..clear()
      ..addAll(List<double>.filled(lvl.pressureSwitches.length, 0.0));
  }

  double patience = 1.0;
  double bladder = 1.0;
  double noiseLevel = 0.0; // Stealth mode: 0..1
  double bowlProgress = 0.0;
  double secondaryBowlProgress = 0.0;
  int bowlHits = 0;
  int normalHits = 0;
  int bullseyeHits = 0;
  int rimHits = 0;
  int closedLidHits = 0;
  int messHits = 0;
  int bankedHits = 0;
  int bumperHits = 0;
  int collectedBonusCoins = 0;
  int totalEmitted = 0;
  int comboStreak = 0;
  int maxCombo = 0;
  int bonusPoints = 0;
  bool winningWasBank = false;

  // Interactive prop state
  final Set<int> collectedCoinRings = {};
  final Map<int, double> bumperPulses = {};
  double wheelAngle = 0.0;
  int wheelHits = 0;

  bool isWon = false;
  FailReason failReason = FailReason.none;

  final List<StreamParticle> particles = [];
  final List<StreamParticle> _particlePool = [];
  final List<SplashBurstParticle> bursts = [];
  final List<FloatingCallout> callouts = [];
  final List<PuddleDecal> decals = [];
  final List<WaterRipple> ripples = [];
  final List<EngineEvent> pendingEvents = [];
  final List<ReplayFrame> replayFrames = [];
  final List<List<double>> bestShotArc = [];

  /// Soft caps for VFX lists; QualityService may tighten these from outside.
  int burstCap = 90;
  int rippleCap = 10;
  int decalCap = 48;

  double get _primaryQuota =>
      _level.hasDualTarget ? _level.targetBowlDrops * 0.5 : _level.targetBowlDrops.toDouble();

  double get primaryFill => (bowlProgress / _primaryQuota).clamp(0.0, 1.0);

  double get secondaryFill => _level.hasDualTarget
      ? (secondaryBowlProgress / _primaryQuota).clamp(0.0, 1.0)
      : 1.0;

  double get bowlFill => _level.hasDualTarget
      ? ((primaryFill + secondaryFill) * 0.5).clamp(0.0, 1.0)
      : primaryFill;

  double get wheelProgress => _level.waterwheel == null
      ? 1.0
      : (wheelHits / _level.waterwheel!.requiredDrops).clamp(0.0, 1.0);

  double get messRatio =>
      (messHits / _level.maxMessDrops).clamp(0.0, 1.0);

  double get accuracy {
    final settled = totalEmitted - particles.length;
    if (settled <= 0) return 1.0;
    return (bowlHits / settled).clamp(0.0, 1.0);
  }

  double get bullseyeRatio =>
      bowlHits == 0 ? 0.0 : (bullseyeHits / bowlHits).clamp(0.0, 1.0);

  double get flushAnimProgress => _flushAnimProgress;

  /// Applies a consumable supply boost mid-round cleanly.
  bool applySupplyBoost(SupplyKind kind) {
    if (isWon || failReason != FailReason.none) return false;
    switch (kind) {
      case SupplyKind.extraTime:
        patience = (patience + 0.40).clamp(0.0, 1.0);
        _spawnCallout(
          WorldMetrics.characterX + 12,
          230,
          CalloutId.extraTime,
          AppColors.mint,
        );
        pendingEvents.add(EngineEvent.lidFlipped);
        return true;
      case SupplyKind.reserveTank:
        bladder = (bladder + 0.30).clamp(0.0, 1.0);
        _spawnCallout(
          WorldMetrics.characterX + 12,
          230,
          CalloutId.reserveTank,
          AppColors.azure,
        );
        pendingEvents.add(EngineEvent.lidFlipped);
        return true;
      case SupplyKind.steadyHand:
        if (steadyBoostActive) return false;
        steadyBoostActive = true;
        currentPhysics = currentPhysics.copyWith(
          spread: (currentPhysics.spread * 0.5).clamp(0.02, 1.0),
          grogginess: (currentPhysics.grogginess * 0.45).clamp(0.0, 1.0),
        );
        _spawnCallout(
          WorldMetrics.characterX + 12,
          230,
          CalloutId.steadyAim,
          AppColors.gold,
        );
        pendingEvents.add(EngineEvent.lidFlipped);
        return true;
      case SupplyKind.extraChance:
        return false; // Handled at game-screen level for lives!
    }
  }

  Offset get characterFootPosition {
    const baseX = WorldMetrics.characterX;
    const baseY = WorldMetrics.floorY;
    return switch (_level.stance) {
      CharacterStance.standing => const Offset(baseX, baseY),
      CharacterStance.crouching => const Offset(baseX, baseY),
      CharacterStance.tiptoe => const Offset(baseX, baseY - 38.0),
      CharacterStance.balancing => Offset(
          baseX + math.sin(elapsedSec * 2.1) * 14.0,
          baseY - 6.0 + math.cos(elapsedSec * 4.2) * 3.5,
        ),
      CharacterStance.wobbly => Offset(
          baseX + math.sin(elapsedSec * 3.0) * 6.0,
          baseY - math.sin(elapsedSec * 6.0).abs() * 4.0,
        ),
      CharacterStance.floating => Offset(
          baseX + math.sin(elapsedSec * 1.1) * 10.0,
          baseY - 34.0 + math.sin(elapsedSec * 1.7) * 24.0,
        ),
    };
  }

  Offset get hipPivot {
    final foot = characterFootPosition;
    final legHeight = _level.stance == CharacterStance.crouching ? 54.0 : 88.0;
    return Offset(foot.dx + 4.0, foot.dy - legHeight);
  }

  double get currentToiletX {
    if (_level.toiletSlideAmplitude <= 0) return _level.toiletX;
    return (_level.toiletX +
            math.sin(elapsedSec * _level.toiletSlideSpeed) *
                _level.toiletSlideAmplitude)
        .clamp(560.0, 860.0);
  }

  double get currentBowlRimY {
    if (_level.toiletBobAmplitude <= 0) return _level.bowlRimY;
    return _level.bowlRimY +
        math.sin(elapsedSec * _level.toiletBobSpeed) *
            _level.toiletBobAmplitude;
  }

  List<(BounceSurface, Offset, Offset)> get activeDeflectors {
    return [
      for (final s in _level.deflectors)
        () {
          final dx = s.oscillateX == 0
              ? 0.0
              : math.sin(elapsedSec * s.oscillateSpeed) * s.oscillateX;
          final dy = s.oscillateY == 0
              ? 0.0
              : math.sin(elapsedSec * s.oscillateSpeed) * s.oscillateY;
          final delta = Offset(dx, dy);
          return (s, s.start + delta, s.end + delta);
        }(),
      for (var i = 0; i < _level.pressureSwitches.length; i++)
        if (!(i < pressureSwitchOpen.length && pressureSwitchOpen[i]))
          if (_level.pressureSwitches[i].gate != null)
            (
              _level.pressureSwitches[i].gate!,
              _level.pressureSwitches[i].gate!.start,
              _level.pressureSwitches[i].gate!.end,
            ),
    ];
  }

  List<(Offset, Offset, double)> get activeRotatingPaddles {
    return [
      for (final pad in _level.rotatingPaddles)
        () {
          final ang = (pad.startAngleDeg * math.pi / 180.0) +
              pad.angularSpeed * elapsedSec;
          final end = Offset(
            pad.pivot.dx + math.cos(ang) * pad.length,
            pad.pivot.dy + math.sin(ang) * pad.length,
          );
          return (pad.pivot, end, pad.restitution);
        }(),
    ];
  }

  double get effectiveAngleDeg {
    final stanceSway = _level.stance == CharacterStance.balancing
        ? math.sin(elapsedSec * 2.1) * (steadyBoostActive ? 2.0 : 4.5)
        : 0.0;
    final organicTremor =
        _swayNoise.getNoise2(elapsedSec * 1.4, _level.index.toDouble());
    final sway =
        currentPhysics.grogginess * 12.5 * organicTremor + stanceSway;
    return (aimAngleDeg + sway).clamp(-25.0, 82.0);
  }

  /// Muzzle used for player aim input / solvers — no sway (must stay stable).
  Offset get aimNozzleOrigin => _nozzleAtAngle(aimAngleDeg);

  /// Visual muzzle (includes sway / balancing tremor).
  Offset get nozzleOrigin => _nozzleAtAngle(effectiveAngleDeg);

  Offset _nozzleAtAngle(double angleDeg) {
    final pivot = hipPivot;
    final rad = angleDeg * math.pi / 180.0;
    return Offset(
      pivot.dx + math.cos(rad * 0.35) * 26.0,
      pivot.dy - 12.0 - math.sin(rad * 0.35) * 10.0,
    );
  }

  double get muzzleSpeed {
    final pressureMult = 0.72 + 0.28 * flowPressure.clamp(0.4, 1.35);
    return (285.0 + aimForce * 575.0) * currentPhysics.thrust * pressureMult;
  }

  double get gravity {
    final mult = activeModifiers.contains(ChallengeModifier.heavyGravity)
        ? 1.38
        : 1.0;
    return 560.0 * currentPhysics.density * mult;
  }

  double get windAccelX {
    final modMult = activeModifiers.contains(ChallengeModifier.monsoon) ? 2.0 : 1.0;
    final baseDraft = draftInverted ? -currentPhysics.draft : currentPhysics.draft;
    if (baseDraft.abs() < 0.02) return 0.0;
    final gust = 1.0 +
        0.18 * _windNoise.getNoise2(elapsedSec * 0.75, _level.index * 3.1);
    return baseDraft * 340.0 * modMult * gust;
  }

  double get effectiveHalfWidth {
    final base = activeModifiers.contains(ChallengeModifier.microTarget)
        ? math.max(24.0, _level.bowlHalfWidth * 0.7)
        : _level.bowlHalfWidth;
    return base + gauntletMods.catchRadiusBonus;
  }

  double get _bullseyeHalfFrac => 0.44 * gauntletMods.bullseyeRadiusMult;

  Offset currentBubbleCenter(int index) {
    final b = _level.soapBubbles[index];
    return Offset(
      b.startCenter.dx + math.sin(elapsedSec * 1.4 + index * 1.7) * 26.0,
      b.startCenter.dy + math.cos(elapsedSec * 1.9 + index * 2.3) * 18.0,
    );
  }

  Offset get p2NozzleOrigin {
    final rad = p2AngleDeg * math.pi / 180.0;
    return Offset(
      848.0 - math.cos(rad * 0.35) * 26.0,
      382.0 - 12.0 - math.sin(rad * 0.35) * 10.0,
    );
  }

  void setP2Aim({double? angleDeg, double? force}) {
    if (angleDeg != null) {
      p2AngleDeg = angleDeg.clamp(
        WorldMetrics.minAngleDeg,
        WorldMetrics.maxAngleDeg,
      );
    }
    if (force != null) {
      p2Force = force.clamp(
        WorldMetrics.minForce,
        WorldMetrics.maxForce,
      );
    }
  }

  void fireChargedBurst() {
    if (!burstMode || isWon || failReason != FailReason.none) return;
    final powerScale = (0.65 + burstCharge * 0.65).clamp(0.65, 1.30);
    _emissionId++;
    _seqInEmission = 0;
    final count = (12 + (burstCharge * 12).round()).clamp(10, 24);
    for (var i = 0; i < count && bladder > 0.0; i++) {
      _emitDroplet(speedMultiplier: powerScale, tightSpread: true);
    }
    isChargingBurst = false;
    burstCharge = 0.0;
    pendingEvents.add(EngineEvent.quipWoah);
  }

  Offset? get currentBlockerCenter {
    final b = _level.movingBlocker;
    if (b == null) return null;
    final mid = (b.minX + b.maxX) * 0.5;
    final amp = (b.maxX - b.minX) * 0.5;
    final freq = b.speed / math.max(20.0, amp);
    return Offset(mid + math.sin(elapsedSec * freq) * amp, b.y);
  }

  void setAim({double? angleDeg, double? force, double? pressure}) {
    if (angleDeg != null) {
      aimAngleDeg = angleDeg.clamp(
        WorldMetrics.minAngleDeg,
        WorldMetrics.maxAngleDeg,
      );
    }
    if (force != null) {
      aimForce = force.clamp(
        WorldMetrics.minForce,
        WorldMetrics.maxForce,
      );
    }
    if (pressure != null) {
      flowPressure = pressure.clamp(0.45, 1.30);
    }
  }

  /// Analytic + 3-pass wind-compensated solver so tapping anywhere sets an accurate arc!
  void solveAimForWorldPoint(Offset targetPoint) {
    final origin = aimNozzleOrigin;
    final dx = (targetPoint.dx - origin.dx).clamp(40.0, 860.0);
    final dy = origin.dy - targetPoint.dy; // positive up
    var aimDx = dx;
    var chosenDeg = 32.0;
    var solvedForce = aimForce;

    for (var pass = 0; pass < 3; pass++) {
      chosenDeg =
          (math.atan2(dy, aimDx) * 180.0 / math.pi + 28.0).clamp(6.0, 70.0);
      final rad = chosenDeg * math.pi / 180.0;
      final cosA = math.cos(rad);
      final denom = aimDx * math.tan(rad) - dy;
      if (denom > 12.0 && cosA > 0.08) {
        final vSq = (gravity * aimDx * aimDx) / (2.0 * cosA * cosA * denom);
        if (vSq > 0) {
          final v = math.sqrt(vSq);
          final t = aimDx / (v * cosA);
          aimDx = (dx - 0.5 * windAccelX * t * t).clamp(30.0, 950.0);
          final pressureMult = 0.72 + 0.28 * flowPressure.clamp(0.4, 1.35);
          final baseSpeed = v / (currentPhysics.thrust * pressureMult);
          solvedForce = ((baseSpeed - 285.0) / 575.0).clamp(
            WorldMetrics.minForce,
            WorldMetrics.maxForce,
          );
        }
      }
    }
    setAim(angleDeg: chosenDeg, force: solvedForce);
  }

  void toggleLid() {
    if (isWon || failReason != FailReason.none) return;
    if (!_level.hasLiftableLid) return;
    lidOpen = !lidOpen;
    pendingEvents.add(EngineEvent.lidFlipped);
  }

  void resetForLevel(
    LevelConfig newLevel, {
    double? initialAngleDeg,
    double? initialForce,
  }) {
    _level = newLevel;
    currentPhysics = newLevel.physics;
    lidOpen = !newLevel.startsWithLidClosed;
    steadyBoostActive = false;
    isFlowing = false;
    flowPressure = 1.0;
    if (initialAngleDeg != null) {
      aimAngleDeg = initialAngleDeg.clamp(
        WorldMetrics.minAngleDeg,
        WorldMetrics.maxAngleDeg,
      );
    }
    if (initialForce != null) {
      aimForce = initialForce.clamp(
        WorldMetrics.minForce,
        WorldMetrics.maxForce,
      );
    }
    _wasFlowing = false;
    elapsedSec = 0.0;
    _surgeTimer = 0.0;
    _emitAccumulator = 0.0;
    _replayAccumulator = 0.0;
    _flushAnimProgress = 0.0;
    targetHitPulse = 0.0;
    blockerCalloutCooldown = 0.0;
    _emissionId = 0;
    _seqInEmission = 0;
    patience = 1.0;
    bladder = 1.0;
    noiseLevel = 0.0;
    bowlProgress = 0.0;
    secondaryBowlProgress = 0.0;
    bowlHits = 0;
    normalHits = 0;
    bullseyeHits = 0;
    rimHits = 0;
    closedLidHits = 0;
    messHits = 0;
    bankedHits = 0;
    bumperHits = 0;
    collectedBonusCoins = 0;
    totalEmitted = 0;
    comboStreak = 0;
    maxCombo = 0;
    bonusPoints = 0;
    winningWasBank = false;
    _comboKeeperArmed = true;
    _lastDropUsed = false;
    _luckySevenCounter = 0;
    collectedCoinRings.clear();
    bumperPulses.clear();
    wheelAngle = 0.0;
    wheelHits = 0;
    isWon = false;
    failReason = FailReason.none;
    for (final p in particles) {
      _recycleParticle(p);
    }
    particles.clear();
    bursts.clear();
    callouts.clear();
    decals.clear();
    ripples.clear();
    pendingEvents.clear();
    replayFrames.clear();
    bestShotArc.clear();
    _initLevelProps(newLevel);
  }

  StreamParticle _acquireParticle({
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
    if (_particlePool.isNotEmpty) {
      final p = _particlePool.removeLast();
      p.reset(
        x: x,
        y: y,
        vx: vx,
        vy: vy,
        radius: radius,
        emissionId: emissionId,
        seq: seq,
        owner: owner,
        fillWeight: fillWeight,
      );
      return p;
    }
    return StreamParticle(
      x: x,
      y: y,
      vx: vx,
      vy: vy,
      radius: radius,
      emissionId: emissionId,
      seq: seq,
      owner: owner,
      fillWeight: fillWeight,
    );
  }

  void _recycleParticle(StreamParticle p) {
    if (_particlePool.length < 256) {
      _particlePool.add(p);
    }
  }

  void _compactDeadParticles() {
    var write = 0;
    for (var i = 0; i < particles.length; i++) {
      final p = particles[i];
      if (p.alive) {
        if (write != i) particles[write] = p;
        write++;
      } else {
        _recycleParticle(p);
      }
    }
    particles.length = write;
  }

  void step(double dt) {
    final clampedDt = dt.clamp(0.0, 0.05);
    if (clampedDt <= 0) return;

    if (isWon) {
      _flushAnimProgress =
          (_flushAnimProgress + clampedDt * 1.1).clamp(0.0, 1.0);
      _stepVisualEffects(clampedDt);
      return;
    }

    if (failReason != FailReason.none) {
      _stepVisualEffects(clampedDt);
      return;
    }

    const subStepMax = 1 / 120;
    var remaining = clampedDt;
    while (remaining > 1e-6) {
      final h = remaining > subStepMax ? subStepMax : remaining;
      _stepSingle(h);
      remaining -= h;
      if (isWon || failReason != FailReason.none) break;
    }
    propWorld?.step(clampedDt);
  }

  void _stepSingle(double dt) {
    elapsedSec += dt;
    if (blockerCalloutCooldown > 0) {
      blockerCalloutCooldown = math.max(0.0, blockerCalloutCooldown - dt);
    }
    if (fanSfxCooldown > 0) {
      fanSfxCooldown = math.max(0.0, fanSfxCooldown - dt);
    }

    if (draftInverted && draftInvertTimer > 0) {
      draftInvertTimer = math.max(0.0, draftInvertTimer - dt);
      vaneAngle += dt * 7.0;
      if (draftInvertTimer <= 0) draftInverted = false;
    }

    if (_level.isSensorBoss) {
      if (sensorStunTimer > 0) {
        sensorStunTimer = math.max(0.0, sensorStunTimer - dt);
      } else {
        _sensorCycleTimer += dt;
        if (_sensorCycleTimer >= 3.4) {
          _sensorCycleTimer = 0.0;
          if (lidOpen) {
            lidOpen = false;
            pendingEvents.add(EngineEvent.lidFlipped);
          }
        }
      }
    }

    if (_level.isCarouselBoss) {
      _carouselTimer += dt;
      if (_carouselTimer >= 2.8) {
        _carouselTimer = 0.0;
        carouselActiveSlot = (carouselActiveSlot + 1) % 3;
      }
    }

    if (burstMode && isChargingBurst && !isWon && failReason == FailReason.none) {
      burstCharge = (burstCharge + dt * 0.95).clamp(0.0, 1.0);
    }

    if (stealthMode && noiseLevel > 0) {
      noiseLevel = math.max(0.0, noiseLevel - 0.045 * dt);
    }

    final surgeInterval = activeModifiers.contains(ChallengeModifier.monsoon) &&
            _level.surgeIntervalSec <= 0
        ? 4.0
        : _level.surgeIntervalSec;
    if (surgeInterval > 0) {
      _surgeTimer += dt;
      if (_surgeTimer >= surgeInterval) {
        _surgeTimer = 0.0;
        _triggerPhysicsSurge();
      }
    }

    final activelyStreaming = !burstMode && isFlowing && bladder > 0.0;
    if (activelyStreaming || isChargingBurst) {
      patience = (patience + 0.018 * dt).clamp(0.0, 1.0);
    } else if (_level.patienceDrainPerSec > 0) {
      patience = (patience - (_level.patienceDrainPerSec / 100.0) * dt)
          .clamp(0.0, 1.0);
      if (patience <= 0.0) {
        _fail(FailReason.patienceOut);
        return;
      }
    }

    if (activelyStreaming) {
      if (!_wasFlowing) {
        _emissionId++;
        _seqInEmission = 0;
      }
      _wasFlowing = true;
      final emitRate =
          44.0 * (0.72 + 0.28 * flowPressure) * gauntletMods.emitRateMult;
      _emitAccumulator += dt * emitRate;
      while (_emitAccumulator >= 1.0 && bladder > 0.0) {
        _emitAccumulator -= 1.0;
        _emitDroplet();
      }
    } else {
      _wasFlowing = false;
      _emitAccumulator = 0.0;
    }

    if (splitDuelMode && p2Flowing && p2Bladder > 0.0) {
      _p2EmitAccumulator += dt * 42.0;
      while (_p2EmitAccumulator >= 1.0 && p2Bladder > 0.0) {
        _p2EmitAccumulator -= 1.0;
        _emitP2Droplet();
      }
    }

    // Absorbent Sponge saturation dripping downward
    final sponge = _level.spongePad;
    if (sponge != null && spongeHits >= sponge.capacity) {
      _spongeDripAccumulator += dt * 12.0;
      if (_spongeDripAccumulator >= 1.0) {
        _spongeDripAccumulator -= 1.0;
        particles.add(
          _acquireParticle(
            x: sponge.rect.left + _rng.nextDouble() * sponge.rect.width,
            y: sponge.rect.bottom + 4.0,
            vx: 0.0,
            vy: 60.0,
            radius: 3.8,
            emissionId: 999,
            seq: 0,
          ),
        );
      }
    }

    // Record compact frames for instant replay scrubbing
    _replayAccumulator += dt;
    if (_replayAccumulator >= 0.06) {
      _replayAccumulator = 0.0;
      replayFrames.add(
        ReplayFrame(
          angleDeg: effectiveAngleDeg,
          aimForce: aimForce,
          particles: [
            for (var i = 0; i < particles.length; i += 2)
              Offset(particles[i].x, particles[i].y),
          ],
          bowlFill: primaryFill,
          secondaryFill: secondaryFill,
        ),
      );
      if (replayFrames.length > 52) {
        replayFrames.removeAt(0);
      }
    }

    final g = gravity;
    final wx = windAccelX;
    final rimY = currentBowlRimY;
    final tx = currentToiletX;
    final hw = effectiveHalfWidth;
    final deflectors = activeDeflectors;
    final blockerPos = currentBlockerCenter;
    final blocker = _level.movingBlocker;
    final wheel = _level.waterwheel;
    final hasTank = _level.targetKind == TargetKind.toilet ||
        _level.targetKind == TargetKind.goldenThrone;

    // Index loop so splitter (and similar) can safely spawn children mid-frame.
    for (var pi = 0; pi < particles.length; pi++) {
      final p = particles[pi];
      if (!p.alive) continue;
      final prevX = p.x;
      final prevY = p.y;

      var steamLift = 0.0;
      if (_level.hasSteamUpdraft &&
          (p.x - tx).abs() < hw * 1.45 &&
          p.y < rimY &&
          p.y > rimY - 210.0) {
        steamLift = 240.0;
      }

      var localG = g;
      if (_level.gravityFlipStrips.isNotEmpty) {
        for (final strip in _level.gravityFlipStrips) {
          if (strip.rect.contains(Offset(p.x, p.y))) {
            localG = -g;
            break;
          }
        }
      }

      p.vx += wx * dt;
      p.vy += (localG - steamLift) * dt;

      // Air Vents (localized fan force)
      if (_level.airVents.isNotEmpty) {
        for (final vent in _level.airVents) {
          final dx = p.x - vent.center.dx;
          final dy = p.y - vent.center.dy;
          if (dx * dx + dy * dy <= vent.radius * vent.radius) {
            p.vx += vent.forceX * dt;
            p.vy += vent.forceY * dt;
            if (fanSfxCooldown <= 0) {
              fanSfxCooldown = 0.35;
              pendingEvents.add(EngineEvent.fanWhoosh);
            }
          }
        }
      }

      // Wind Tunnels (strong directional box force)
      if (_level.windTunnels.isNotEmpty) {
        for (final tunnel in _level.windTunnels) {
          if (tunnel.rect.contains(Offset(p.x, p.y))) {
            p.vx += tunnel.forceX * dt;
            p.vy += tunnel.forceY * dt;
            if (fanSfxCooldown <= 0) {
              fanSfxCooldown = 0.28;
              pendingEvents.add(EngineEvent.fanWhoosh);
            }
          }
        }
      }

      // Gravity Orbs (slingshot orbital attraction)
      if (_level.gravityOrbs.isNotEmpty) {
        for (final orb in _level.gravityOrbs) {
          final dx = orb.center.dx - p.x;
          final dy = orb.center.dy - p.y;
          final distSq = dx * dx + dy * dy;
          if (distSq <= orb.radius * orb.radius && distSq > 140.0) {
            final dist = math.sqrt(distSq);
            final pull = orb.strength * (1.0 - dist / orb.radius) * 2.2;
            p.vx += (dx / dist) * pull * dt;
            p.vy += (dy / dist) * pull * dt;
          }
        }
      }

      // Slow-Mo Bubble Zones — motion ×velocityScale while inside (no exponential kill).
      var moveScale = 1.0;
      if (_level.slowMoZones.isNotEmpty) {
        for (final zone in _level.slowMoZones) {
          final dx = p.x - zone.center.dx;
          final dy = p.y - zone.center.dy;
          if (dx * dx + dy * dy <= zone.radius * zone.radius) {
            moveScale = zone.velocityScale;
            break;
          }
        }
      }

      p.x += p.vx * dt * moveScale;
      p.y += p.vy * dt * moveScale;

      // Linked Portals (entry -> exit warp preserving velocity speed)
      if (!p.teleported && _level.portals.isNotEmpty) {
        for (final portal in _level.portals) {
          final dx = p.x - portal.entry.dx;
          final dy = p.y - portal.entry.dy;
          final hitR = portal.radius + p.radius;
          if (dx * dx + dy * dy <= hitR * hitR) {
            final spd = math.sqrt(p.vx * p.vx + p.vy * p.vy).clamp(160.0, 1200.0);
            final rad = portal.exitAngleDeg * math.pi / 180.0;
            p.x = portal.exit.dx;
            p.y = portal.exit.dy;
            p.vx = math.cos(rad) * spd;
            p.vy = -math.sin(rad) * spd;
            p.teleported = true;
            p.bounced = true;
            bonusPoints += 30;
            pendingEvents.add(EngineEvent.portalWarp);
            _spawnBurst(portal.entry.dx, portal.entry.dy, 4, AppColors.azure);
            _spawnBurst(portal.exit.dx, portal.exit.dy, 5, AppColors.gold);
            break;
          }
        }
      }

      // Breakable Ice Blocks
      var absorbedByIce = false;
      if (_level.iceBlocks.isNotEmpty) {
        for (var iIdx = 0; iIdx < _level.iceBlocks.length; iIdx++) {
          final hp = iceBlockHp[iIdx] ?? 0;
          if (hp <= 0) continue;
          final rect = _level.iceBlocks[iIdx].rect;
          if (p.x < rect.left ||
              p.x > rect.right ||
              p.y < rect.top ||
              p.y > rect.bottom) {
            continue;
          }
          if (rect.contains(Offset(p.x, p.y))) {
            p.alive = false;
            absorbedByIce = true;
            iceBlockHp[iIdx] = hp - 1;
            pendingEvents.add(EngineEvent.iceCrack);
            _spawnBurst(p.x, p.y, 4, const Color(0xFFBAE6FD));
            if (hp - 1 <= 0) {
              _spawnCallout(
                rect.center.dx,
                rect.top - 12,
                CalloutId.shatter,
                AppColors.azure,
              );
              _spawnBurst(
                rect.center.dx,
                rect.center.dy,
                12,
                const Color(0xFFFFFFFF),
              );
            }
            break;
          }
        }
      }
      if (absorbedByIce) continue;

      // Drifting Soap Bubbles (+Coins!)
      if (_level.soapBubbles.isNotEmpty) {
        for (var sbIdx = 0; sbIdx < _level.soapBubbles.length; sbIdx++) {
          if (poppedBubbles.contains(sbIdx)) continue;
          final sb = _level.soapBubbles[sbIdx];
          final c = currentBubbleCenter(sbIdx);
          final dx = p.x - c.dx;
          final dy = p.y - c.dy;
          final hitR = sb.radius + 6.0;
          if (dx * dx + dy * dy <= hitR * hitR) {
            poppedBubbles.add(sbIdx);
            collectedBonusCoins += sb.coins;
            bonusPoints += 65;
            pendingEvents.add(EngineEvent.bubblePop);
            _spawnBurst(c.dx, c.dy, 8, const Color(0xFFE0F2FE));
            _spawnCallout(
              c.dx,
              c.dy - 14,
              CalloutId.bubblePop,
              AppColors.azure,
              count: sb.coins,
            );
          }
        }
      }

      // Wind Vane Spinner
      if (_level.windVane != null) {
        final vane = _level.windVane!;
        final dx = p.x - vane.center.dx;
        final dy = p.y - vane.center.dy;
        if (dx * dx + dy * dy <= (vane.radius + 5.0) * (vane.radius + 5.0)) {
          p.alive = false;
          vaneAngle += 1.25;
          if (!draftInverted) {
            draftInverted = true;
            _spawnCallout(
              vane.center.dx,
              vane.center.dy - 24,
              CalloutId.windFlipped,
              AppColors.mint,
            );
          }
          draftInvertTimer = 4.2;
          pendingEvents.add(EngineEvent.fanWhoosh);
          _spawnBurst(p.x, p.y, 3, AppColors.mint);
          continue;
        }
      }

      // Absorbent Sponge Pad
      if (sponge != null && spongeHits < sponge.capacity) {
        if (sponge.rect.contains(Offset(p.x, p.y))) {
          p.alive = false;
          spongeHits++;
          pendingEvents.add(EngineEvent.spongeSquish);
          _spawnBurst(p.x, p.y, 2, AppColors.gold);
          if (spongeHits == sponge.capacity) {
            _spawnCallout(
              sponge.rect.center.dx,
              sponge.rect.top - 14,
              CalloutId.spongeSaturated,
              AppColors.coral,
            );
          }
          continue;
        }
      }

      // Sensor Boss Stun Eye
      if (_level.isSensorBoss && _level.sensorCenter != null) {
        final sc = _level.sensorCenter!;
        final dx = p.x - sc.dx;
        final dy = p.y - sc.dy;
        if (dx * dx + dy * dy <= 26.0 * 26.0) {
          p.alive = false;
          sensorHits++;
          _spawnBurst(sc.dx, sc.dy, 3, AppColors.coral);
          if (sensorHits % 5 == 0) {
            sensorStunTimer = 4.8;
            lidOpen = true;
            pendingEvents.add(EngineEvent.sensorZap);
            _spawnCallout(
              sc.dx,
              sc.dy - 26,
              CalloutId.sensorStunned,
              AppColors.mint,
            );
          } else {
            pendingEvents.add(EngineEvent.rimClink);
          }
          continue;
        }
      }

      // Coin rings mid-air
      if (_level.coinRings.isNotEmpty) {
      for (var rIdx = 0; rIdx < _level.coinRings.length; rIdx++) {
        if (collectedCoinRings.contains(rIdx)) continue;
        final ring = _level.coinRings[rIdx];
        final dx = p.x - ring.center.dx;
        final dy = p.y - ring.center.dy;
        final hitR = ring.radius + 6.0;
        if (dx * dx + dy * dy <= hitR * hitR) {
          collectedCoinRings.add(rIdx);
          final ringCoins =
              (ring.coins * gauntletMods.coinRingMult).round().clamp(1, 99);
          collectedBonusCoins += ringCoins;
          bonusPoints += 120;
          pendingEvents.add(EngineEvent.coinPickup);
          _spawnBurst(ring.center.dx, ring.center.dy, 10, AppColors.gold);
          _spawnCallout(
            ring.center.dx,
            ring.center.dy - 14,
            CalloutId.coins,
            AppColors.goldLip,
            count: ring.coins,
          );
        }
      }
      }

      // Box2D Rigid Props (forge2d: knockable cups, rubber ducks, beach balls & seesaws)
      final propWorldActive = propWorld;
      if (propWorldActive != null) {
        final hit = propWorldActive.applyStreamHit(
          x: p.x,
          y: p.y,
          vx: p.vx,
          vy: p.vy,
        );
        if (hit != null) {
          final nx = hit.normal.dx;
          final ny = hit.normal.dy;
          final dot = p.vx * nx + p.vy * ny;
          if (dot < 0) {
            p.vx = (p.vx - 2.0 * dot * nx) * 0.52;
            p.vy = (p.vy - 2.0 * dot * ny) * 0.52;
            p.x += nx * 5.0;
            p.y += ny * 5.0;
            p.bounced = true;
          }
          if (hit.hit) {
            pendingEvents.add(EngineEvent.bumperHit);
            _spawnBurst(p.x, p.y, 3, AppColors.waterCyan);
          }
          if (hit.freshlyKnocked) {
            collectedBonusCoins += 2;
            bonusPoints += 80;
            pendingEvents.add(EngineEvent.coinPickup);
            _spawnCallout(
              hit.propCenter.dx,
              hit.propCenter.dy - 24,
              CalloutId.knock,
              AppColors.goldLip,
            );
          }
        }
      }

      // Pinball BumpCircles
      if (_level.bumpers.isNotEmpty) {
      for (var bIdx = 0; bIdx < _level.bumpers.length; bIdx++) {
        final b = _level.bumpers[bIdx];
        final dx = p.x - b.center.dx;
        final dy = p.y - b.center.dy;
        final minDist = b.radius + p.radius;
        final distSq = dx * dx + dy * dy;
        if (distSq <= minDist * minDist && distSq > 1e-4) {
          final dist = math.sqrt(distSq);
          final nx = dx / dist;
          final ny = dy / dist;
          final dot = p.vx * nx + p.vy * ny;
          if (dot < 0) {
            p.vx = (p.vx - 2.0 * dot * nx) * b.restitution;
            p.vy = (p.vy - 2.0 * dot * ny) * b.restitution;
            p.x = b.center.dx + nx * (minDist + 2.0);
            p.y = b.center.dy + ny * (minDist + 2.0);
            p.bounced = true;
            bumperHits++;
            bonusPoints += 25;
            bumperPulses[bIdx] = 1.0;
            pendingEvents.add(EngineEvent.bumperHit);
            _spawnBurst(p.x, p.y, 4, AppColors.gold);
            _addStealthNoise(0.045);
          }
        }
      }
      }

      // Bounce Pads (energy ×1.15, squash pulse, bumper sfx)
      if (_level.bouncePads.isNotEmpty) {
        for (var bpIdx = 0; bpIdx < _level.bouncePads.length; bpIdx++) {
          final pad = _level.bouncePads[bpIdx];
          final dx = p.x - pad.center.dx;
          final dy = p.y - pad.center.dy;
          final minDist = pad.radius + p.radius;
          final distSq = dx * dx + dy * dy;
          if (distSq <= minDist * minDist && distSq > 1e-4) {
            final dist = math.sqrt(distSq);
            final nx = dx / dist;
            final ny = dy / dist;
            final dot = p.vx * nx + p.vy * ny;
            if (dot < 0) {
              p.vx = (p.vx - 2.0 * dot * nx) * pad.energy;
              p.vy = (p.vy - 2.0 * dot * ny) * pad.energy;
              p.x = pad.center.dx + nx * (minDist + 2.0);
              p.y = pad.center.dy + ny * (minDist + 2.0);
              p.bounced = true;
              bumperHits++;
              bonusPoints += 28;
              bouncePadPulses[bpIdx] = 1.0;
              pendingEvents.add(EngineEvent.bumperHit);
              _spawnBurst(p.x, p.y, 5, AppColors.mint);
              _addStealthNoise(0.04);
            }
          }
        }
      }

      // Splitter Prism → 3 children sharing fillWeight
      if (_level.splitterPrisms.isNotEmpty && p.fillWeight > 0.05) {
        for (final prism in _level.splitterPrisms) {
          final dx = p.x - prism.center.dx;
          final dy = p.y - prism.center.dy;
          final hitR = prism.radius + p.radius;
          if (dx * dx + dy * dy > hitR * hitR) continue;
          final spd =
              math.sqrt(p.vx * p.vx + p.vy * p.vy).clamp(140.0, 1100.0);
          final baseAng = math.atan2(-p.vy, p.vx);
          final spread = prism.spreadDeg * math.pi / 180.0;
          final childW = p.fillWeight / 3.0;
          p.alive = false;
          pendingEvents.add(EngineEvent.portalWarp);
          _spawnBurst(prism.center.dx, prism.center.dy, 6, AppColors.azure);
          for (var k = -1; k <= 1; k++) {
            final ang = baseAng + k * spread;
            particles.add(
              _acquireParticle(
                x: prism.center.dx + math.cos(ang) * (prism.radius + 6),
                y: prism.center.dy - math.sin(ang) * (prism.radius + 6),
                vx: math.cos(ang) * spd,
                vy: -math.sin(ang) * spd,
                radius: p.radius * 0.92,
                emissionId: p.emissionId,
                seq: p.seq + 40 + k,
                owner: p.owner,
                fillWeight: childW,
              ),
            );
          }
          break;
        }
        if (!p.alive) continue;
      }

      // Pressure Switch (+ optional gate / lid)
      if (_level.pressureSwitches.isNotEmpty) {
        for (var sIdx = 0; sIdx < _level.pressureSwitches.length; sIdx++) {
          final sw = _level.pressureSwitches[sIdx];
          if (pressureSwitchOpen.length <= sIdx) continue;
          if (sw.switchRect.contains(Offset(p.x, p.y))) {
            p.alive = false;
            pressureSwitchHits[sIdx] = pressureSwitchHits[sIdx] + 1;
            pendingEvents.add(EngineEvent.spongeSquish);
            _spawnBurst(p.x, p.y, 2, AppColors.gold);
            if (!pressureSwitchOpen[sIdx] &&
                pressureSwitchHits[sIdx] >= sw.requiredDrops) {
              pressureSwitchOpen[sIdx] = true;
              if (sw.opensLid) lidOpen = true;
              if (sw.resetSec != null) {
                pressureSwitchResetTimers[sIdx] = sw.resetSec!;
              }
              pendingEvents.add(EngineEvent.lidFlipped);
              _spawnCallout(
                sw.switchRect.center.dx,
                sw.switchRect.top - 12,
                CalloutId.lockOpened,
                AppColors.mint,
              );
            }
            break;
          }
        }
        if (!p.alive) continue;
      }

      // Waterwheel spin mechanic
      if (wheel != null) {
        final dx = p.x - wheel.center.dx;
        final dy = p.y - wheel.center.dy;
        if (dx * dx + dy * dy <= (wheel.radius + 5.0) * (wheel.radius + 5.0)) {
          p.alive = false;
          wheelAngle += 0.45;
          wheelHits++;
          bonusPoints += 15;
          pendingEvents.add(EngineEvent.wheelSpun);
          _spawnBurst(p.x, p.y, 3, AppColors.waterCyan);
          if (wheelHits >= wheel.requiredDrops && !lidOpen) {
            lidOpen = true;
            pendingEvents.add(EngineEvent.lidFlipped);
            _spawnCallout(
              tx,
              rimY - 36,
              CalloutId.lockOpened,
              AppColors.mintLip,
            );
          }
          continue;
        }
      }

      // Photobombing MovingBlocker (cat / seagull)
      if (blocker != null && blockerPos != null) {
        final halfW = blocker.width * 0.5;
        if (p.x >= blockerPos.dx - halfW &&
            p.x <= blockerPos.dx + halfW &&
            p.y >= blockerPos.dy - 14.0 &&
            p.y <= blockerPos.dy + 14.0) {
          p.vy = -p.vy.abs() * 0.48;
          p.vx = -p.vx * 0.45;
          p.y = blockerPos.dy - 15.0;
          _breakCombo();
          pendingEvents.add(EngineEvent.blockerHit);
          _addStealthNoise(0.06);
          _spawnBurst(p.x, p.y, 3, AppColors.coral);
          if (blockerCalloutCooldown <= 0) {
            blockerCalloutCooldown = 1.1;
            _spawnCallout(
              blockerPos.dx,
              blockerPos.dy - 24,
              blocker.kind == 'cat' ? CalloutId.meow : CalloutId.squawk,
              AppColors.coral,
            );
          }
          continue;
        }
      }

      if (deflectors.isNotEmpty) {
        for (final item in deflectors) {
          final s = item.$1;
          if (_collideSegment(
            p,
            prevX,
            prevY,
            item.$2,
            item.$3,
            s.restitution,
          )) {
            p.bounced = true;
            pendingEvents.add(EngineEvent.rimClink);
            _spawnBurst(p.x, p.y, 3, AppColors.waterCyan);
            _addStealthNoise(0.04);
          }
        }
      }

      // Rotating paddles (segment deflectors)
      final paddles = activeRotatingPaddles;
      if (paddles.isNotEmpty) {
        for (final pad in paddles) {
          if (_collideSegment(p, prevX, prevY, pad.$1, pad.$2, pad.$3)) {
            p.bounced = true;
            pendingEvents.add(EngineEvent.rimClink);
            _spawnBurst(p.x, p.y, 3, AppColors.gold);
            _addStealthNoise(0.035);
          }
        }
      }

      if (hasTank) {
        final tankLeft = tx + hw + 6.0;
        final tankRight = tankLeft + 44.0;
        final tankTop = rimY - 88.0;
        if (p.x >= tankLeft &&
            p.x <= tankRight &&
            p.y >= tankTop &&
            p.y <= WorldMetrics.floorY) {
          p.alive = false;
          _registerMess(p.x, p.y, isWall: true, color: AppColors.streamEdge);
          continue;
        }
      }

      if (!lidOpen &&
          p.vy > 0 &&
          prevY <= rimY - 4.0 &&
          p.y >= rimY - 4.0 &&
          p.x >= tx - hw - 6.0 &&
          p.x <= tx + hw + 6.0) {
        closedLidHits++;
        p.y = rimY - 5.0;
        p.vy = -p.vy.abs() * 0.42;
        p.vx = (p.vx * 0.45) + (_rng.nextDouble() - 0.5) * 190.0;
        pendingEvents.add(EngineEvent.rimClink);
        _spawnBurst(p.x, p.y, 4, AppColors.streamCore);
        _addStealthNoise(0.065);
        continue;
      }

      // Secondary Dual Target hit check
      if (_level.hasDualTarget) {
        final stx = _level.secondaryTargetX!;
        final sRimY = _level.secondaryTargetRimY!;
        final shw = _level.secondaryTargetHalfWidth;
        if (p.vy > 0 &&
            prevY <= sRimY + 12.0 &&
            p.y >= sRimY - 2.0 &&
            p.x >= stx - shw - 6.0 &&
            p.x <= stx + shw + 6.0) {
          final dist = (p.x - stx).abs();
          if (dist <= shw - 2.0) {
            p.alive = false;
            bowlHits++;
            comboStreak++;
            if (comboStreak > maxCombo) maxCombo = comboStreak;
            final isBull = dist <= shw * _bullseyeHalfFrac;
            if (isBull) {
              bullseyeHits++;
              secondaryBowlProgress += 1.5;
              targetHitPulse = 1.0;
              pendingEvents.add(EngineEvent.bullseyeHit);
            } else {
              normalHits++;
              secondaryBowlProgress += 1.0;
              pendingEvents.add(EngineEvent.splashIn);
            }
            if (p.bounced) bankedHits++;
            _spawnBurst(p.x, sRimY + 4.0, 4, _targetSplashColor(isBull));
            if (_checkDualOrSingleWin(wasBank: p.bounced)) return;
            continue;
          }
        }
      }

      if (lidOpen &&
          p.vy > 0 &&
          prevY <= rimY + 12.0 &&
          p.y >= rimY - 2.0 &&
          p.x >= tx - hw - 10.0 &&
          p.x <= tx + hw + 10.0) {
        final distFromCenter = (p.x - tx).abs();
        // Fragile splash-back narrows effective safe width slightly if blasting at > 1.15 pressure
        final splashPenalty = (_level.fragileSplashBack && flowPressure > 1.14)
            ? 7.0
            : (flowPressure < 0.78 ? -3.0 : 0.0);
        if (distFromCenter <= (hw - 3.0 - splashPenalty)) {
          p.alive = false;
          bowlHits++;
          comboStreak++;
          if (comboStreak > maxCombo) maxCombo = comboStreak;

          final isBullseye = distFromCenter <= hw * _bullseyeHalfFrac;
          final burstColor = _targetSplashColor(isBullseye);
          if (p.bounced) bankedHits++;

          if (splitDuelMode) {
            final gain = isBullseye ? 1.5 : 1.0;
            if (p.owner == 2) {
              p2DuelFill = (p2DuelFill + gain / _level.targetBowlDrops).clamp(0.0, 1.0);
              bowlProgress += gain * 0.5;
              if (p2DuelFill >= 1.0) {
                splitDuelWinner = 2;
                isWon = true;
                isFlowing = false;
                p2Flowing = false;
                pendingEvents.add(EngineEvent.levelWon);
                return;
              }
            } else {
              p1DuelFill = (p1DuelFill + gain / _level.targetBowlDrops).clamp(0.0, 1.0);
              bowlProgress += gain * 0.5;
              if (p1DuelFill >= 1.0) {
                splitDuelWinner = 1;
                isWon = true;
                isFlowing = false;
                p2Flowing = false;
                pendingEvents.add(EngineEvent.levelWon);
                return;
              }
            }
            pendingEvents.add(isBullseye ? EngineEvent.bullseyeHit : EngineEvent.splashIn);
            _spawnBurst(p.x, rimY + 4.0, 4, burstColor);
            continue;
          }

          if (_level.isCarouselBoss && carouselActiveSlot != 0) {
            // Hit a soapy decoy bowl during Dish Carousel boss!
            _spawnBurst(p.x, rimY + 2.0, 6, const Color(0xFFFFFFFF));
            pendingEvents.add(EngineEvent.bubblePop);
            if (bowlHits % 6 == 0) {
              _spawnCallout(tx, rimY - 22, CalloutId.soapDecoy, AppColors.coral);
            }
            continue;
          }

          if (isBullseye) {
            bullseyeHits++;
            bowlProgress += _fillGain(isBullseye: true, p: p);
            targetHitPulse = 1.0;
            bonusPoints += 25 + (p.bounced ? 35 : 0);
            if (stealthMode) {
              noiseLevel = math.max(0.0, noiseLevel - 0.012);
              pendingEvents.add(EngineEvent.stealthQuiet);
            } else {
              pendingEvents.add(EngineEvent.bullseyeHit);
            }
            _spawnBurst(p.x, rimY + 4.0, 5, burstColor);
            if (bullseyeHits == 1 || bullseyeHits % 12 == 0) {
              final id = p.bounced
                  ? CalloutId.bankBullseye
                  : stealthMode
                      ? CalloutId.stealthSilent
                      : (_level.targetKind == TargetKind.campfire ||
                              _level.targetKind == TargetKind.jiko)
                          ? CalloutId.steamBullseye
                          : CalloutId.bullseye;
              _spawnCallout(tx, rimY - 18, id, AppColors.gold);
            }
          } else {
            normalHits++;
            bowlProgress += _fillGain(isBullseye: false, p: p);
            bonusPoints += p.bounced ? 30 : 10;
            pendingEvents.add(EngineEvent.splashIn);
            _spawnBurst(p.x, rimY + 4.0, 4, burstColor);
            _addStealthNoise(0.010 * flowPressure);
            if (p.bounced && bowlHits % 10 == 1) {
              _spawnCallout(tx, rimY - 16, CalloutId.bankShot, AppColors.azure);
            }
          }

          if (bestShotArc.isEmpty && (bowlHits == 1 || p.bounced)) {
            _captureBestArcSnapshot();
          }

          ripples.add(
            WaterRipple(xOffset: p.x - tx, isBullseye: isBullseye),
          );
          while (ripples.length > rippleCap) {
            ripples.removeAt(0);
          }

          if (_checkDualOrSingleWin(wasBank: p.bounced)) return;
          continue;
        } else if (_level.targetKind != TargetKind.pond &&
            _level.targetKind != TargetKind.bush &&
            _level.targetKind != TargetKind.maizeRow &&
            _level.targetKind != TargetKind.acacia) {
          rimHits++;
          _breakCombo();
          p.y = rimY - 2.0;
          p.vy = -p.vy.abs() * (flowPressure > 1.12 ? 0.50 : 0.36);
          p.vx = (p.x < tx ? -1.0 : 1.0) * (75.0 + _rng.nextDouble() * 85.0);
          pendingEvents.add(EngineEvent.rimClink);
          _addStealthNoise(0.055 * flowPressure);
          _spawnBurst(p.x, rimY, 3, const Color(0xFFFFFFFF));
          continue;
        }
      }

      if (rimY < WorldMetrics.floorY - 30.0 &&
          p.y > rimY + 10.0 &&
          p.y < WorldMetrics.floorY &&
          p.x >= tx - hw + 6.0 &&
          p.x <= tx + hw - 6.0 &&
          _level.targetKind != TargetKind.urinal &&
          _level.targetKind != TargetKind.basketballHoop) {
        p.alive = false;
        _registerMess(p.x, p.y, isWall: false, color: AppColors.streamEdge);
        continue;
      }

      if (p.x >= WorldMetrics.backWallX) {
        p.alive = false;
        _registerMess(
          WorldMetrics.backWallX - 2.0,
          p.y.clamp(60.0, WorldMetrics.floorY - 4.0),
          isWall: true,
          color: AppColors.streamEdge,
        );
        continue;
      }

      if (p.x <= WorldMetrics.leftWallX || p.y <= WorldMetrics.ceilingY) {
        p.alive = false;
        _spawnBurst(p.x, p.y, 3, AppColors.streamEdge);
        continue;
      }

      if (p.y >= WorldMetrics.floorY) {
        p.alive = false;
        _registerMess(
          p.x.clamp(WorldMetrics.leftWallX + 10.0, WorldMetrics.backWallX - 10.0),
          WorldMetrics.floorY,
          isWall: false,
          color: AppColors.streamEdge,
        );
      }
    }

    _compactDeadParticles();

    if (bladder <= 0.0 && particles.isEmpty && !isWon) {
      if (gauntletMods.lastDrop && !_lastDropUsed) {
        _lastDropUsed = true;
        bladder = 1.0;
        pendingEvents.add(EngineEvent.quipRelief);
      } else {
        _fail(FailReason.bladderEmpty);
        return;
      }
    }

    if (messHits >= _level.maxMessDrops && !isWon) {
      _fail(FailReason.messOverflow);
      return;
    }

    _stepVisualEffects(dt);
  }

  void _breakCombo() {
    if (gauntletMods.comboKeeper && _comboKeeperArmed && comboStreak > 0) {
      _comboKeeperArmed = false;
      return;
    }
    comboStreak = 0;
  }

  double _fillGain({required bool isBullseye, required StreamParticle p}) {
    var gain = (isBullseye ? 1.5 : 1.0) * p.fillWeight;
    if (p.bounced) gain += gauntletMods.bankBonusFill;
    _luckySevenCounter++;
    if (gauntletMods.luckySeven && _luckySevenCounter % 7 == 0) {
      gain *= 2.0;
    }
    return gain;
  }

  Color _targetSplashColor(bool isBullseye) {
    if (isBullseye) return AppColors.gold;
    return switch (_level.targetKind) {
      TargetKind.bush => const Color(0xFF4ADE80),
      TargetKind.campfire => const Color(0xFFE2E8F0),
      TargetKind.snowPile => const Color(0xFFBAE6FD),
      TargetKind.crater => const Color(0xFFA78BFA),
      _ => AppColors.waterCyan,
    };
  }

  void _emitDroplet({double speedMultiplier = 1.0, bool tightSpread = false}) {
    final perDropCost = (1.0 / (_level.targetBowlDrops * _level.bladderCapacity)) *
        gauntletMods.bladderCostMult;
    bladder = (bladder - perDropCost).clamp(0.0, 1.0);
    totalEmitted++;

    final origin = nozzleOrigin;
    final spreadMult = tightSpread ? 0.15 : 1.0;
    final spreadAngleDeg =
        _gaussianApprox() * (currentPhysics.spread * 12.5 * spreadMult);
    final angleRad = (effectiveAngleDeg + spreadAngleDeg) * math.pi / 180.0;
    final speedJitter =
        1.0 + _gaussianApprox() * (currentPhysics.spread * 0.09 * spreadMult);
    final speed = muzzleSpeed * speedMultiplier * speedJitter.clamp(0.7, 1.35);

    particles.add(
      _acquireParticle(
        x: origin.dx,
        y: origin.dy,
        vx: math.cos(angleRad) * speed,
        vy: -math.sin(angleRad) * speed,
        radius: (tightSpread ? 4.4 : 3.5) +
            (1.0 - currentPhysics.spread * 0.35) * 1.4,
        emissionId: _emissionId,
        seq: _seqInEmission++,
        owner: 1,
      ),
    );
  }

  void _emitP2Droplet() {
    final perDropCost = 1.0 / (_level.targetBowlDrops * _level.bladderCapacity);
    p2Bladder = (p2Bladder - perDropCost).clamp(0.0, 1.0);
    final origin = p2NozzleOrigin;
    final angleRad = (180.0 - p2AngleDeg) * math.pi / 180.0;
    final speed = (285.0 + p2Force * 575.0) * currentPhysics.thrust;
    particles.add(
      _acquireParticle(
        x: origin.dx,
        y: origin.dy,
        vx: math.cos(angleRad) * speed,
        vy: -math.sin(angleRad) * speed,
        radius: 4.1,
        emissionId: _emissionId + 500,
        seq: _seqInEmission++,
        owner: 2,
      ),
    );
  }

  double _gaussianApprox() {
    return (_rng.nextDouble() + _rng.nextDouble() + _rng.nextDouble()) - 1.5;
  }

  bool _collideSegment(
    StreamParticle p,
    double prevX,
    double prevY,
    Offset start,
    Offset end,
    double restitution,
  ) {
    final ax = start.dx;
    final ay = start.dy;
    final bx = end.dx;
    final by = end.dy;

    final abx = bx - ax;
    final aby = by - ay;
    final abLenSq = abx * abx + aby * aby;
    if (abLenSq < 1e-4) return false;

    final t = (((p.x - ax) * abx + (p.y - ay) * aby) / abLenSq).clamp(0.0, 1.0);
    final closestX = ax + t * abx;
    final closestY = ay + t * aby;
    final dx = p.x - closestX;
    final dy = p.y - closestY;
    final distSq = dx * dx + dy * dy;
    final hitRadius = p.radius + 5.0;

    if (distSq <= hitRadius * hitRadius) {
      final len = math.sqrt(abLenSq);
      var nx = -aby / len;
      var ny = abx / len;
      if ((prevX - closestX) * nx + (prevY - closestY) * ny < 0) {
        nx = -nx;
        ny = -ny;
      }
      final dot = p.vx * nx + p.vy * ny;
      if (dot < 0) {
        p.vx = (p.vx - 2.0 * dot * nx) * restitution;
        p.vy = (p.vy - 2.0 * dot * ny) * restitution;
        p.x = closestX + nx * (hitRadius + 1.5);
        p.y = closestY + ny * (hitRadius + 1.5);
        return true;
      }
    }
    return false;
  }

  void _registerMess(
    double x,
    double y, {
    required bool isWall,
    required Color color,
  }) {
    messHits++;
    _breakCombo();
    _spawnBurst(x, y, 4, color);
    pendingEvents.add(EngineEvent.floorSplat);
    _addStealthNoise(isWall ? 0.08 * flowPressure : 0.068 * flowPressure);
    if (decals.length < decalCap) {
      decals.add(
        PuddleDecal(
          x: x,
          y: y,
          radiusX: isWall ? 4.0 : 8.0 + _rng.nextDouble() * 9.0,
          radiusY: isWall ? 9.0 + _rng.nextDouble() * 6.0 : 2.8,
          isWall: isWall,
        ),
      );
    }
  }

  void _addStealthNoise(double amount) {
    if (!stealthMode || isWon || failReason != FailReason.none) return;
    noiseLevel = (noiseLevel + amount).clamp(0.0, 1.0);
    if (noiseLevel >= 1.0) {
      pendingEvents.add(EngineEvent.sleeperWoke);
      _fail(FailReason.wokeSleeper);
    }
  }

  bool _checkDualOrSingleWin({required bool wasBank}) {
    final wonNow = _level.hasDualTarget
        ? (bowlProgress >= _primaryQuota &&
            secondaryBowlProgress >= _primaryQuota)
        : (bowlProgress >= _level.targetBowlDrops);
    if (!wonNow) return false;
    isWon = true;
    isFlowing = false;
    winningWasBank = wasBank;
    pendingEvents.add(EngineEvent.levelWon);
    return true;
  }

  void _captureBestArcSnapshot() {
    bestShotArc.clear();
    final pts = computeSightStub(steps: 14, totalTime: 0.72);
    for (final p in pts) {
      bestShotArc.add([p.dx, p.dy]);
    }
  }

  void _spawnBurst(double x, double y, int count, Color color) {
    for (var i = 0; i < count; i++) {
      final a = -math.pi * _rng.nextDouble();
      final sp = 45.0 + _rng.nextDouble() * 115.0;
      bursts.add(
        SplashBurstParticle(
          x: x,
          y: y,
          vx: math.cos(a) * sp,
          vy: math.sin(a) * sp - 25.0,
          radius: 1.8 + _rng.nextDouble() * 2.2,
          color: color,
        ),
      );
    }
    if (bursts.length > burstCap) {
      bursts.removeRange(0, bursts.length - burstCap);
    }
  }

  void _spawnCallout(
    double x,
    double y,
    CalloutId id,
    Color color, {
    int? count,
  }) {
    callouts.add(
      FloatingCallout(x: x, y: y, id: id, color: color, count: count),
    );
    if (callouts.length > 5) {
      callouts.removeAt(0);
    }
  }

  void _stepVisualEffects(double dt) {
    for (final b in bursts) {
      b.vy += 420.0 * dt;
      b.x += b.vx * dt;
      b.y += b.vy * dt;
      b.life -= b.decay * dt;
    }
    bursts.removeWhere((b) => b.life <= 0);

    for (final c in callouts) {
      c.y -= 28.0 * dt;
      c.life -= 1.2 * dt;
    }
    callouts.removeWhere((c) => c.life <= 0);

    for (final r in ripples) {
      r.progress += dt * 1.9;
    }
    ripples.removeWhere((r) => r.progress >= 1.0);

    if (targetHitPulse > 0.01) {
      targetHitPulse *= math.exp(-dt * 12.0);
    } else {
      targetHitPulse = 0.0;
    }

    for (final key in bumperPulses.keys.toList()) {
      final val = bumperPulses[key]! * math.exp(-dt * 12.0);
      if (val < 0.01) {
        bumperPulses.remove(key);
      } else {
        bumperPulses[key] = val;
      }
    }
    for (final key in bouncePadPulses.keys.toList()) {
      final val = bouncePadPulses[key]! * math.exp(-dt * 10.0);
      if (val < 0.01) {
        bouncePadPulses.remove(key);
      } else {
        bouncePadPulses[key] = val;
      }
    }
    for (var i = 0; i < pressureSwitchResetTimers.length; i++) {
      if (!pressureSwitchOpen[i] || pressureSwitchResetTimers[i] <= 0) continue;
      pressureSwitchResetTimers[i] -= dt;
      if (pressureSwitchResetTimers[i] <= 0) {
        pressureSwitchOpen[i] = false;
        pressureSwitchHits[i] = 0;
        pressureSwitchResetTimers[i] = 0;
      }
    }
  }

  void _triggerPhysicsSurge() {
    final base = _level.physics;
    currentPhysics = PhysicsParams(
      density: (base.density + (_rng.nextDouble() - 0.5) * 0.45).clamp(0.45, 1.95),
      thrust: (base.thrust + (_rng.nextDouble() - 0.5) * 0.35).clamp(0.65, 1.75),
      spread: (base.spread + (_rng.nextDouble() - 0.4) * 0.25).clamp(0.05, 0.85),
      draft: (base.draft + (_rng.nextDouble() - 0.5) * 0.65).clamp(-0.9, 0.9),
      grogginess: steadyBoostActive ? base.grogginess * 0.45 : base.grogginess,
    );
    pendingEvents.add(EngineEvent.physicsShifted);
  }

  void _fail(FailReason reason) {
    failReason = reason;
    isFlowing = false;
    pendingEvents.add(EngineEvent.attemptFailed);
  }

  /// Predictive aim dots — must use stable [aimAngleDeg] / [aimNozzleOrigin]
  /// so the dotted path stays locked to the solid aim line (no sway jumps).
  List<Offset> computeSightStub({int steps = 10, double totalTime = 0.22}) {
    final pts = <Offset>[];
    final origin = aimNozzleOrigin;
    final angleRad = aimAngleDeg * math.pi / 180.0;
    final speed = muzzleSpeed;
    final vx0 = math.cos(angleRad) * speed;
    final vy0 = -math.sin(angleRad) * speed;
    final g = gravity;
    final wx = windAccelX;

    for (var i = 0; i <= steps; i++) {
      final t = (i / steps) * totalTime;
      final px = origin.dx + vx0 * t + 0.5 * wx * t * t;
      final py = origin.dy + vy0 * t + 0.5 * g * t * t;
      pts.add(Offset(px, py));
    }
    return pts;
  }

  LevelResult buildWinResult() {
    final acc = accuracy;
    final messPct = messRatio;
    var stars = 1;
    if (acc >= 0.68 && messPct <= 0.45) stars = 2;
    if (acc >= 0.82 && messPct <= 0.24 && elapsedSec <= 18.0) stars = 3;

    final score = (900 * stars +
            (acc * 700).round() +
            ((1.0 - messPct) * 400).round() +
            (patience * 350).round() +
            bonusPoints)
        .clamp(100, 9999);

    return LevelResult(
      levelIndex: _level.index,
      stars: stars,
      accuracy: acc,
      messPercent: messPct,
      elapsedSec: elapsedSec,
      score: score,
      maxCombo: maxCombo,
      bullseyeRatio: bullseyeRatio,
      coinsEarned: collectedBonusCoins,
      stealthNoise: noiseLevel,
      wasBankWin: winningWasBank || bankedHits > 0,
      bankedHits: bankedHits,
      bumperHits: bumperHits,
      normalHits: normalHits,
      bullseyeHits: bullseyeHits,
      rimHits: rimHits,
      messHits: messHits,
      closedLidHits: closedLidHits,
      coinRingsCollected: collectedCoinRings.length,
      replayFrames: List<ReplayFrame>.unmodifiable(replayFrames),
      partySummary: splitDuelWinner != null
          ? 'Player $splitDuelWinner Wins the Duel!'
          : null,
    );
  }
}
