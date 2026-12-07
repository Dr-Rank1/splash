import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/data/level_code.dart';
import 'package:splash_arcade/data/levels.dart';
import 'package:splash_arcade/engine/physics_engine.dart';
import 'package:splash_arcade/models/game_models.dart';

void main() {
  group('PhysicsEngine & Stage Catalog', () {
    test('all campaign stages have unique scenes, targets & valid physics', () {
      expect(LevelCatalog.allCampaignAndPuzzles.length, greaterThanOrEqualTo(36));
      expect(LevelCatalog.maxStars, LevelCatalog.allCampaignAndPuzzles.length * 3);
      final scenes = LevelCatalog.campaign.map((l) => l.scene).toSet();
      final targets = LevelCatalog.campaign.map((l) => l.targetKind).toSet();
      expect(scenes.length, LevelCatalog.campaign.length);
      expect(targets.length, LevelCatalog.campaign.length);
      for (var i = 0; i < LevelCatalog.allCampaignAndPuzzles.length; i++) {
        final lvl = LevelCatalog.allCampaignAndPuzzles[i];
        expect(lvl.index, i + 1);
        expect(lvl.title, isNotEmpty);
        expect(lvl.physics.density, greaterThan(0.35));
        expect(lvl.physics.thrust, greaterThan(0.4));
      }
    });

    test('endless generator produces deterministic escalating rounds', () {
      final n1 = LevelCatalog.endlessLevel(1, seed: 100);
      final n1b = LevelCatalog.endlessLevel(1, seed: 100);
      final n8 = LevelCatalog.endlessLevel(8, seed: 100);
      expect(n1.title, startsWith('Endless #1'));
      expect(n1.physics.density, n1b.physics.density);
      expect(n8.patienceDrainPerSec, greaterThan(n1.patienceDrainPerSec));
    });

    test('aiming cleanly on Level 1 hits bullseye & triggers victory', () {
      final engine = PhysicsEngine(
        level: LevelCatalog.forCampaignIndex(1),
        randomSeed: 7,
      );
      engine.setAim(angleDeg: 32, force: 0.49);
      engine.isFlowing = true;

      for (var i = 0; i < 240; i++) {
        engine.step(1 / 60);
        if (engine.isWon) break;
      }

      expect(engine.isWon, isTrue);
      expect(engine.bowlFill, 1.0);
      expect(engine.bullseyeHits, greaterThan(0));
      expect(engine.maxCombo, greaterThan(10));
      expect(engine.pendingEvents, contains(EngineEvent.levelWon));

      final res = engine.buildWinResult();
      expect(res.stars, inInclusiveRange(1, 3));
      expect(res.accuracy, greaterThan(0.65));
    });

    test('hesitating without flowing drains patience and fails', () {
      final engine = PhysicsEngine(
        level: LevelCatalog.forCampaignIndex(1),
        randomSeed: 7,
      );
      engine.isFlowing = false;

      for (var i = 0; i < 60 * 26; i++) {
        engine.step(1 / 60);
        if (engine.failReason != FailReason.none) break;
      }

      expect(engine.failReason, FailReason.patienceOut);
      expect(engine.patience, 0.0);
      expect(engine.pendingEvents, contains(EngineEvent.attemptFailed));
    });

    test('closed lid blocks hits until toggled open', () {
      final engine = PhysicsEngine(
        level: LevelCatalog.forCampaignIndex(16),
        randomSeed: 12,
      );
      expect(engine.lidOpen, isFalse);
      engine.setAim(angleDeg: 31, force: 0.48);
      engine.isFlowing = true;

      for (var i = 0; i < 120; i++) {
        engine.step(1 / 60);
      }
      expect(engine.bowlHits, 0);

      engine.toggleLid();
      expect(engine.lidOpen, isTrue);
      expect(engine.pendingEvents, contains(EngineEvent.lidFlipped));
    });

    test('Level 10 swinging curtain oscillates vertically', () {
      final engine = PhysicsEngine(level: LevelCatalog.forCampaignIndex(10));
      expect(engine.level.toiletSlideAmplitude, greaterThan(0));
      final x0 = engine.currentToiletX;
      for (var i = 0; i < 75; i++) {
        engine.step(1 / 60);
      }
      expect((engine.currentToiletX - x0).abs(), greaterThan(20.0));
    });

    test('Level 8 wall urinal swinging stall door oscillates vertically', () {
      final engine = PhysicsEngine(level: LevelCatalog.forCampaignIndex(8));
      final y0 = engine.activeDeflectors.first.$2.dy;
      for (var i = 0; i < 45; i++) {
        engine.step(1 / 60);
      }
      final y1 = engine.activeDeflectors.first.$2.dy;
      expect((y1 - y0).abs(), greaterThan(30.0));
    });

    test('Level 14 Moon Crater astronaut floats dynamically', () {
      final engine = PhysicsEngine(level: LevelCatalog.forCampaignIndex(14));
      expect(engine.level.stance, CharacterStance.floating);
      final foot0 = engine.characterFootPosition;
      for (var i = 0; i < 55; i++) {
        engine.step(1 / 60);
      }
      expect((engine.characterFootPosition.dy - foot0.dy).abs(), greaterThan(8.0));
    });

    test('Level 9 desert cactus oasis mirror banks stream into oasis', () {
      final engine = PhysicsEngine(
        level: LevelCatalog.forCampaignIndex(9),
        randomSeed: 5,
      );
      expect(engine.level.scene, LevelScene.desert);
      expect(engine.level.targetKind, TargetKind.oasis);
      expect(engine.level.deflectors.length, 2);
      expect(engine.activeDeflectors.length, 2);
    });
    test('supply boosts restore patience, tank, and halve spread/sway', () {
      final engine = PhysicsEngine(level: LevelCatalog.forCampaignIndex(11));
      final origSpread = engine.currentPhysics.spread;
      final origGroggy = engine.currentPhysics.grogginess;

      engine.patience = 0.25;
      engine.bladder = 0.40;

      expect(engine.applySupplyBoost(SupplyKind.extraTime), isTrue);
      expect(engine.patience, closeTo(0.65, 0.01));

      expect(engine.applySupplyBoost(SupplyKind.reserveTank), isTrue);
      expect(engine.bladder, closeTo(0.70, 0.01));

      expect(engine.applySupplyBoost(SupplyKind.steadyHand), isTrue);
      expect(engine.currentPhysics.spread, closeTo(origSpread * 0.5, 0.001));
      expect(engine.currentPhysics.grogginess, closeTo(origGroggy * 0.45, 0.001));
      // Cannot stack Steady Aim twice in one round
      expect(engine.applySupplyBoost(SupplyKind.steadyHand), isFalse);
    });

    test('Level 26 waterwheel unlocks lid when spun with drops', () {
      final lvl26 = LevelCatalog.forCampaignIndex(26);
      final engine = PhysicsEngine(level: lvl26, randomSeed: 9);
      expect(engine.lidOpen, isFalse);
      engine.solveAimForWorldPoint(lvl26.waterwheel!.center);
      engine.isFlowing = true;
      for (var i = 0; i < 240; i++) {
        engine.step(1 / 60);
        if (engine.lidOpen) break;
      }
      expect(engine.wheelHits, greaterThan(0));
      expect(engine.lidOpen, isTrue);
    });

    test('Level 27 dual target requires both targets filled', () {
      final lvl27 = LevelCatalog.forCampaignIndex(27);
      expect(lvl27.hasDualTarget, isTrue);
      final engine = PhysicsEngine(level: lvl27);
      // Aim directly onto secondary target first
      engine.solveAimForWorldPoint(
        Offset(lvl27.secondaryTargetX!, lvl27.secondaryTargetRimY!),
      );
      engine.isFlowing = true;
      for (var i = 0; i < 180; i++) {
        engine.step(1 / 60);
      }
      expect(engine.secondaryFill, greaterThan(0.3));
      // Cannot win while primary target is still empty
      expect(engine.isWon, isFalse);
    });

    test('Stealth mode fails with wokeSleeper when loud floor splashes accumulate', () {
      final engine = PhysicsEngine(
        level: LevelCatalog.stealthStage(1),
        stealthMode: true,
        randomSeed: 3,
      );
      // Aim straight into floor with high pressure to trigger spills & noise
      engine.setAim(angleDeg: -10, force: 0.4, pressure: 1.25);
      engine.isFlowing = true;
      for (var i = 0; i < 240; i++) {
        engine.step(1 / 60);
        if (engine.failReason != FailReason.none) break;
      }
      expect(engine.noiseLevel, greaterThan(0.5));
      expect(engine.failReason, FailReason.wokeSleeper);
    });

    test('Daily, Blitz & LevelShareCodec round-trip deterministically', () {
      final d1 = LevelCatalog.dailyChallenge(DateTime(2026, 12, 5));
      final d2 = LevelCatalog.dailyChallenge(DateTime(2026, 12, 5));
      expect(d1.title, d2.title);
      expect(d1.physics.density, d2.physics.density);

      final blitz = LevelCatalog.blitzTarget(1);
      expect(blitz.targetBowlDrops, 38);

      final encoded = LevelShareCodec.encode(
        worldIndex: 25,
        physics: const PhysicsParams(density: 1.15, thrust: 1.2, spread: 0.14),
        bumpers: const [BumpCircle(center: Offset(450, 220), radius: 24)],
      );
      final decoded = LevelShareCodec.tryDecode(encoded);
      expect(decoded, isNotNull);
      expect(decoded!.worldIndex, 25);
      expect(decoded.bumpers.length, 1);
    });

    test('Level 31 Portal Vault teleports droplets behind wall', () {
      final lvl31 = LevelCatalog.forCampaignIndex(31);
      final engine = PhysicsEngine(level: lvl31, randomSeed: 11);
      engine.solveAimForWorldPoint(lvl31.portals.first.entry);
      engine.isFlowing = true;
      for (var i = 0; i < 120; i++) {
        engine.step(1 / 60);
      }
      expect(engine.pendingEvents, contains(EngineEvent.portalWarp));
    });

    test('Heat ChallengeModifiers adjust effective gravity & target width', () {
      final lvl1 = LevelCatalog.forCampaignIndex(1);
      final normal = PhysicsEngine(level: lvl1);
      final heated = PhysicsEngine(
        level: lvl1,
        activeModifiers: {
          ChallengeModifier.heavyGravity,
          ChallengeModifier.microTarget,
        },
      );
      expect(heated.gravity, greaterThan(normal.gravity));
      expect(heated.effectiveHalfWidth, lessThan(normal.effectiveHalfWidth));
    });

    test('Burst Puzzle and Simultaneous Split Duel emit and score cleanly', () {
      final burstEngine = PhysicsEngine(
        level: LevelCatalog.burstPuzzleStage(1),
        burstMode: true,
      );
      burstEngine.isChargingBurst = true;
      for (var i = 0; i < 40; i++) {
        burstEngine.step(1 / 60);
      }
      expect(burstEngine.burstCharge, greaterThan(0.4));
      burstEngine.fireChargedBurst();
      expect(burstEngine.totalEmitted, greaterThan(10));

      final duelEngine = PhysicsEngine(
        level: LevelCatalog.splitDuelStage(),
        splitDuelMode: true,
      );
      duelEngine.p2Flowing = true;
      for (var i = 0; i < 30; i++) {
        duelEngine.step(1 / 60);
      }
      expect(duelEngine.particles.any((p) => p.owner == 2), isTrue);
    });

    test('Level 33 IceBlock shatters, Level 34 WindVane flips wind, Level 35 Sensor stuns', () {
      final lvl33 = LevelCatalog.forCampaignIndex(33);
      final e33 = PhysicsEngine(level: lvl33, randomSeed: 5);
      e33.solveAimForWorldPoint(lvl33.iceBlocks.first.rect.center);
      e33.isFlowing = true;
      for (var i = 0; i < 180; i++) {
        e33.step(1 / 60);
      }
      expect(e33.iceBlockHp[0]!, lessThan(lvl33.iceBlocks.first.maxHp));

      final lvl34 = LevelCatalog.forCampaignIndex(34);
      final e34 = PhysicsEngine(level: lvl34, randomSeed: 5);
      e34.solveAimForWorldPoint(lvl34.windVane!.center);
      e34.isFlowing = true;
      for (var i = 0; i < 120; i++) {
        e34.step(1 / 60);
        if (e34.draftInverted) break;
      }
      expect(e34.draftInverted, isTrue);

      final lvl35 = LevelCatalog.forCampaignIndex(35);
      final e35 = PhysicsEngine(level: lvl35, randomSeed: 5);
      e35.lidOpen = false;
      e35.solveAimForWorldPoint(lvl35.sensorCenter!);
      e35.isFlowing = true;
      for (var i = 0; i < 120; i++) {
        e35.step(1 / 60);
        if (e35.sensorStunTimer > 0) break;
      }
      expect(e35.sensorStunTimer, greaterThan(0));
      expect(e35.lidOpen, isTrue);
    });

    test('Box2D RigidPropWorld props react dynamically to stream impacts', () {
      final lvl1 = LevelCatalog.forCampaignIndex(1);
      final engine = PhysicsEngine(level: lvl1, randomSeed: 7);
      addTearDown(engine.dispose);
      expect(engine.rigidProps.length, 1);
      final startCenter = engine.rigidProps.first.center;
      engine.solveAimForWorldPoint(startCenter);
      engine.isFlowing = true;
      for (var i = 0; i < 150; i++) {
        engine.step(1 / 60);
      }
      final endCenter = engine.rigidProps.first.center;
      expect((endCenter - startCenter).distance, greaterThan(20.0));
      expect(engine.collectedBonusCoins, greaterThan(0));
    });
  });
}
