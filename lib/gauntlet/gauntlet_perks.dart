import 'dart:math' as math;

import '../models/game_models.dart';

/// Perk rarity used for weighted Gauntlet offers.
enum PerkRarity { common, rare, legendary }

/// Optional curse traded for a legendary perk or double coins.
enum CurseKind {
  gusty('gusty'),
  leakyTank('leaky'),
  skinnyRim('skinny');

  const CurseKind(this.id);
  final String id;

  static CurseKind? fromId(String? id) {
    for (final c in CurseKind.values) {
      if (c.id == id) return c;
    }
    return null;
  }
}

/// Roguelite perk ids for Gauntlet runs.
enum PerkKind {
  wideBowl('wide_bowl', PerkRarity.common),
  steadyHands('steady_hands', PerkRarity.common),
  deepTank('deep_tank', PerkRarity.common),
  bankBonus('bank_bonus', PerkRarity.rare),
  secondWind('second_wind', PerkRarity.legendary),
  luckyRings('lucky_rings', PerkRarity.rare),
  slowDrain('slow_drain', PerkRarity.common),
  magnetMouth('magnet_mouth', PerkRarity.rare),
  comboKeeper('combo_keeper', PerkRarity.rare),
  bigSpender('big_spender', PerkRarity.common),
  iceBreaker('ice_breaker', PerkRarity.rare),
  windWhisperer('wind_whisper', PerkRarity.common),
  bullseyeBoost('bullseye_boost', PerkRarity.legendary),
  lastDrop('last_drop', PerkRarity.legendary),
  fastFingers('fast_fingers', PerkRarity.common),
  luckySeven('lucky_seven', PerkRarity.legendary);

  const PerkKind(this.id, this.rarity);
  final String id;
  final PerkRarity rarity;

  static PerkKind? fromId(String? id) {
    for (final p in PerkKind.values) {
      if (p.id == id) return p;
    }
    return null;
  }

  static List<PerkKind> get all => PerkKind.values;
}

/// Runtime engine knobs derived from owned Gauntlet perks (no constant edits).
class GauntletMods {
  const GauntletMods({
    this.bankBonusFill = 0.0,
    this.comboKeeper = false,
    this.lastDrop = false,
    this.coinRingMult = 1.0,
    this.catchRadiusBonus = 0.0,
    this.bullseyeRadiusMult = 1.0,
    this.emitRateMult = 1.0,
    this.bladderCostMult = 1.0,
    this.luckySeven = false,
    this.coinMult = 1.0,
  });

  static const none = GauntletMods();

  final double bankBonusFill;
  final bool comboKeeper;
  final bool lastDrop;
  final double coinRingMult;
  final double catchRadiusBonus;
  final double bullseyeRadiusMult;
  final double emitRateMult;
  final double bladderCostMult;
  final bool luckySeven;
  final double coinMult;

  factory GauntletMods.fromPerks(Iterable<PerkKind> perks) {
    var bank = 0.0;
    var keeper = false;
    var last = false;
    var rings = 1.0;
    var catchBonus = 0.0;
    var bull = 1.0;
    var emit = 1.0;
    var bladderCost = 1.0;
    var seven = false;
    var coins = 1.0;
    for (final p in perks) {
      switch (p) {
        case PerkKind.bankBonus:
          bank += 0.5;
        case PerkKind.comboKeeper:
          keeper = true;
        case PerkKind.lastDrop:
          last = true;
        case PerkKind.luckyRings:
          rings *= 2.0;
        case PerkKind.magnetMouth:
          catchBonus += 8.0;
        case PerkKind.bullseyeBoost:
          bull *= 1.20;
        case PerkKind.fastFingers:
          emit *= 1.10;
          bladderCost /= 1.10;
        case PerkKind.luckySeven:
          seven = true;
        case PerkKind.bigSpender:
          coins *= 1.20;
        default:
          break;
      }
    }
    return GauntletMods(
      bankBonusFill: bank,
      comboKeeper: keeper,
      lastDrop: last,
      coinRingMult: rings,
      catchRadiusBonus: catchBonus,
      bullseyeRadiusMult: bull,
      emitRateMult: emit,
      bladderCostMult: bladderCost,
      luckySeven: seven,
      coinMult: coins,
    );
  }
}

/// Applies Gauntlet perks/curses to a **copy** of [base] (catalog stays pure).
class PerkModifiers {
  PerkModifiers._();

  static LevelConfig applyToLevel(
    LevelConfig base, {
    required Iterable<PerkKind> perks,
    required Iterable<CurseKind> curses,
  }) {
    var physics = base.physics;
    var half = base.bowlHalfWidth;
    var drain = base.patienceDrainPerSec;
    var bladder = base.bladderCapacity;
    var ice = base.iceBlocks;

    for (final p in perks) {
      switch (p) {
        case PerkKind.wideBowl:
          half *= 1.12;
        case PerkKind.steadyHands:
          physics = physics.copyWith(
            grogginess: physics.grogginess * 0.75,
            spread: physics.spread * 0.75,
          );
        case PerkKind.deepTank:
          bladder *= 1.20;
        case PerkKind.slowDrain:
          drain *= 0.80;
        case PerkKind.windWhisperer:
          physics = physics.copyWith(draft: physics.draft * 0.75);
        case PerkKind.iceBreaker:
          ice = [
            for (final b in ice)
              IceBlock(
                rect: b.rect,
                maxHp: math.max(1, (b.maxHp * 0.5).round()),
              ),
          ];
        default:
          break;
      }
    }

    for (final c in curses) {
      switch (c) {
        case CurseKind.gusty:
          physics = physics.copyWith(draft: physics.draft * 1.25);
        case CurseKind.leakyTank:
          bladder *= 0.85;
        case CurseKind.skinnyRim:
          half *= 0.90;
      }
    }

    return LevelConfig(
      index: base.index,
      title: base.title,
      subtitle: base.subtitle,
      physics: physics,
      scene: base.scene,
      targetKind: base.targetKind,
      outfit: base.outfit,
      stance: base.stance,
      toiletX: base.toiletX,
      bowlRimY: base.bowlRimY,
      bowlHalfWidth: half,
      startsWithLidClosed: base.startsWithLidClosed,
      patienceDrainPerSec: drain,
      bladderCapacity: bladder,
      maxMessDrops: base.maxMessDrops,
      targetBowlDrops: base.targetBowlDrops,
      toiletBobAmplitude: base.toiletBobAmplitude,
      toiletBobSpeed: base.toiletBobSpeed,
      toiletSlideAmplitude: base.toiletSlideAmplitude,
      toiletSlideSpeed: base.toiletSlideSpeed,
      surgeIntervalSec: base.surgeIntervalSec,
      deflectors: base.deflectors,
      bumpers: base.bumpers,
      coinRings: base.coinRings,
      waterwheel: base.waterwheel,
      movingBlocker: base.movingBlocker,
      secondaryTargetX: base.secondaryTargetX,
      secondaryTargetRimY: base.secondaryTargetRimY,
      secondaryTargetHalfWidth: base.secondaryTargetHalfWidth,
      secondaryTargetKind: base.secondaryTargetKind,
      fragileSplashBack: base.fragileSplashBack,
      hasSteamUpdraft: base.hasSteamUpdraft,
      portals: base.portals,
      airVents: base.airVents,
      gravityOrbs: base.gravityOrbs,
      iceBlocks: ice,
      soapBubbles: base.soapBubbles,
      windVane: base.windVane,
      spongePad: base.spongePad,
      bouncePads: base.bouncePads,
      splitterPrisms: base.splitterPrisms,
      slowMoZones: base.slowMoZones,
      pressureSwitches: base.pressureSwitches,
      rotatingPaddles: base.rotatingPaddles,
      gravityFlipStrips: base.gravityFlipStrips,
      windTunnels: base.windTunnels,
      isSensorBoss: base.isSensorBoss,
      sensorCenter: base.sensorCenter,
      isCarouselBoss: base.isCarouselBoss,
      physicsProps: base.physicsProps,
      hint: base.hint,
    );
  }

  /// Weighted draw of [count] unique perks not already owned.
  static List<PerkKind> offerChoices(
    math.Random rng, {
    required Set<PerkKind> owned,
    int count = 3,
  }) {
    final pool = PerkKind.all.where((p) => !owned.contains(p)).toList();
    if (pool.isEmpty) return const [];
    final picks = <PerkKind>[];
    final working = [...pool];
    while (picks.length < count && working.isNotEmpty) {
      final weights = [
        for (final p in working)
          switch (p.rarity) {
            PerkRarity.common => 60,
            PerkRarity.rare => 30,
            PerkRarity.legendary => 10,
          },
      ];
      final total = weights.fold<int>(0, (a, b) => a + b);
      var roll = rng.nextInt(total);
      var idx = 0;
      for (var i = 0; i < working.length; i++) {
        roll -= weights[i];
        if (roll < 0) {
          idx = i;
          break;
        }
      }
      picks.add(working.removeAt(idx));
    }
    return picks;
  }
}
