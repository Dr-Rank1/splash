import 'dart:math' as math;

import '../data/levels.dart';
import '../models/game_models.dart';
import 'gauntlet_perks.dart';

/// UI / run phase for a Gauntlet session.
enum GauntletPhase {
  playing,
  perkOffer,
  summary,
}

/// Seeded roguelite run: up to [maxRounds] endless-style stages with bosses.
class GauntletRun {
  GauntletRun({
    required this.seed,
    required this.weekly,
    this.maxRounds = 12,
    this.startingLives = 3,
  }) : _rng = math.Random(seed);

  /// Classic (non-weekly) run seed from wall clock.
  factory GauntletRun.fresh({int? seed}) {
    final s = seed ?? DateTime.now().millisecondsSinceEpoch & 0x7fffffff;
    return GauntletRun(seed: s, weekly: false);
  }

  /// ISO-week seeded weekly challenge (shared across players that week).
  factory GauntletRun.weekly([DateTime? now]) {
    final n = now ?? DateTime.now().toUtc();
    final week = isoWeekKey(n);
    final seed = weeklySeedForKey(week);
    return GauntletRun(seed: seed, weekly: true)..weekKey = week;
  }

  final int seed;
  final bool weekly;
  final int maxRounds;
  final int startingLives;
  final math.Random _rng;

  String? weekKey;
  GauntletPhase phase = GauntletPhase.playing;
  int round = 1;
  int lives = 3;
  int coinsEarned = 0;
  int score = 0;
  final List<PerkKind> perks = [];
  final List<CurseKind> curses = [];
  List<PerkKind> currentOffer = const [];
  bool doubleCoinsDeal = false;
  bool finished = false;
  bool clearedAll = false;

  int get depth => math.max(0, round - (phase == GauntletPhase.playing ? 0 : 0));
  /// Rounds successfully cleared.
  int clearedRounds = 0;

  bool get isBossRound => round % 4 == 0;
  bool get hasMoreRounds => round < maxRounds;
  GauntletMods get mods => GauntletMods.fromPerks(perks);

  static String isoWeekKey(DateTime utc) {
    // ISO week: Thursday-based year + week number.
    final day = DateTime.utc(utc.year, utc.month, utc.day);
    final thursday = day.add(Duration(days: 4 - (day.weekday)));
    final firstThursday = DateTime.utc(thursday.year, 1, 4);
    final week1Monday = firstThursday.subtract(
      Duration(days: firstThursday.weekday - 1),
    );
    final week =
        1 + ((thursday.difference(week1Monday).inDays) / 7).floor();
    return '${thursday.year}-W${week.toString().padLeft(2, '0')}';
  }

  static int weeklySeedForKey(String weekKey) {
    var h = 0x811c9dc5;
    for (final c in weekKey.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0x7fffffff;
    }
    return h == 0 ? 1 : h;
  }

  /// Boss stage indices for rounds 4/8/12 (and repeats).
  static const bossOrder = [35, 36, 48, 34, 30];

  LevelConfig levelForCurrentRound() {
    final raw = _rawLevelForRound(round);
    return PerkModifiers.applyToLevel(
      raw,
      perks: perks,
      curses: curses,
    );
  }

  LevelConfig _rawLevelForRound(int r) {
    if (r % 4 == 0) {
      final bossIdx = bossOrder[((r ~/ 4) - 1) % bossOrder.length];
      final base = LevelCatalog.forCampaignIndex(bossIdx);
      return LevelConfig(
        index: r,
        title: 'Gauntlet Boss #$r • ${base.title}',
        subtitle: base.subtitle,
        physics: base.physics,
        scene: base.scene,
        targetKind: base.targetKind,
        outfit: base.outfit,
        stance: base.stance,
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
        patienceDrainPerSec: base.patienceDrainPerSec + 0.3,
        bladderCapacity: base.bladderCapacity + 0.15,
        targetBowlDrops: base.targetBowlDrops,
        maxMessDrops: base.maxMessDrops,
        hint: base.hint,
      );
    }
    final endless = LevelCatalog.endlessLevel(r, seed: seed + r * 7919);
    // Re-wrap so the HUD round index matches Gauntlet depth.
    return LevelConfig(
      index: r,
      title: 'Gauntlet #$r • ${endless.title}',
      subtitle: endless.subtitle,
      physics: endless.physics,
      scene: endless.scene,
      targetKind: endless.targetKind,
      outfit: endless.outfit,
      stance: endless.stance,
      toiletX: endless.toiletX,
      bowlRimY: endless.bowlRimY,
      bowlHalfWidth: endless.bowlHalfWidth,
      startsWithLidClosed: endless.startsWithLidClosed,
      patienceDrainPerSec: endless.patienceDrainPerSec,
      bladderCapacity: endless.bladderCapacity,
      maxMessDrops: endless.maxMessDrops,
      targetBowlDrops: endless.targetBowlDrops,
      toiletBobAmplitude: endless.toiletBobAmplitude,
      toiletBobSpeed: endless.toiletBobSpeed,
      toiletSlideAmplitude: endless.toiletSlideAmplitude,
      toiletSlideSpeed: endless.toiletSlideSpeed,
      surgeIntervalSec: endless.surgeIntervalSec,
      deflectors: endless.deflectors,
      bumpers: endless.bumpers,
      coinRings: endless.coinRings,
      waterwheel: endless.waterwheel,
      movingBlocker: endless.movingBlocker,
      portals: endless.portals,
      airVents: endless.airVents,
      gravityOrbs: endless.gravityOrbs,
      iceBlocks: endless.iceBlocks,
      soapBubbles: endless.soapBubbles,
      windVane: endless.windVane,
      spongePad: endless.spongePad,
      bouncePads: endless.bouncePads,
      splitterPrisms: endless.splitterPrisms,
      slowMoZones: endless.slowMoZones,
      pressureSwitches: endless.pressureSwitches,
      rotatingPaddles: endless.rotatingPaddles,
      gravityFlipStrips: endless.gravityFlipStrips,
      windTunnels: endless.windTunnels,
      physicsProps: endless.physicsProps,
      hint: endless.hint,
    );
  }

  /// Coins for clearing the current round (before perk coin multipliers).
  int coinsForClear() {
    final base = 10 + (clearedRounds + 1) * 2;
    final bossBonus = isBossRound ? 18 : 0;
    return base + bossBonus;
  }

  int endChestCoins() {
    final depthBonus = clearedRounds * 4;
    final clearBonus = clearedAll ? 40 : 0;
    return 20 + depthBonus + clearBonus;
  }

  void onRoundWon({required int roundScore}) {
    final raw = coinsForClear();
    final mult = mods.coinMult * (doubleCoinsDeal ? 2.0 : 1.0);
    coinsEarned += (raw * mult).round();
    score += roundScore;
    clearedRounds++;
    doubleCoinsDeal = false;

    if (!hasMoreRounds) {
      clearedAll = true;
      coinsEarned += endChestCoins();
      finished = true;
      phase = GauntletPhase.summary;
      return;
    }

    currentOffer = PerkModifiers.offerChoices(
      _rng,
      owned: perks.toSet(),
    );
    if (currentOffer.isEmpty) {
      round++;
      phase = GauntletPhase.playing;
    } else {
      phase = GauntletPhase.perkOffer;
    }
  }

  void onRoundFailed() {
    lives = math.max(0, lives - 1);
    if (lives <= 0) {
      coinsEarned += endChestCoins() ~/ 2;
      finished = true;
      phase = GauntletPhase.summary;
    }
  }

  /// Accept a normal perk from the offer, then advance.
  void pickPerk(PerkKind perk) {
    if (!currentOffer.contains(perk)) return;
    perks.add(perk);
    if (perk == PerkKind.secondWind) {
      lives += 1;
    }
    _advanceAfterPerk();
  }

  /// Risky Deal: take [curse] for either a legendary from the offer or double coins.
  void acceptRiskyDeal({
    required CurseKind curse,
    PerkKind? legendaryPerk,
    bool wantDoubleCoins = false,
  }) {
    curses.add(curse);
    if (legendaryPerk != null && legendaryPerk.rarity == PerkRarity.legendary) {
      if (!perks.contains(legendaryPerk)) {
        perks.add(legendaryPerk);
        if (legendaryPerk == PerkKind.secondWind) lives += 1;
      }
    } else if (wantDoubleCoins) {
      doubleCoinsDeal = true;
    }
    _advanceAfterPerk();
  }

  void skipPerkOffer() => _advanceAfterPerk();

  void _advanceAfterPerk() {
    currentOffer = const [];
    round++;
    phase = GauntletPhase.playing;
  }
}
