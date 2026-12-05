import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_splash/data/levels.dart';
import 'package:midnight_splash/engine/physics_engine.dart';
import 'package:midnight_splash/models/game_models.dart';

void main() {
  group('PhysicsEngine & 16-Level Catalog', () {
    test('all 16 campaign levels have valid progressive definitions', () {
      expect(LevelCatalog.campaign.length, 16);
      for (var i = 0; i < LevelCatalog.campaign.length; i++) {
        final lvl = LevelCatalog.campaign[i];
        expect(lvl.index, i + 1);
        expect(lvl.title, isNotEmpty);
        expect(lvl.physics.density, greaterThan(0.4));
        expect(lvl.physics.thrust, greaterThan(0.4));
      }
    });

    test('endless generator produces deterministic escalating rounds', () {
      final n1 = LevelCatalog.endlessLevel(1, seed: 100);
      final n1b = LevelCatalog.endlessLevel(1, seed: 100);
      final n8 = LevelCatalog.endlessLevel(8, seed: 100);
      expect(n1.title, 'Endless Round #1');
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
        level: LevelCatalog.forCampaignIndex(5),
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

    test('Level 8 rolling toilet slides horizontally over time', () {
      final engine = PhysicsEngine(level: LevelCatalog.forCampaignIndex(8));
      final x0 = engine.currentToiletX;
      engine.step(0.016);
      // Advance ~1.25s so sin changes noticeably
      for (var i = 0; i < 75; i++) {
        engine.step(1 / 60);
      }
      expect((engine.currentToiletX - x0).abs(), greaterThan(20.0));
    });

    test('Level 9 angled mirror deflector banks stream into bowl', () {
      final engine = PhysicsEngine(
        level: LevelCatalog.forCampaignIndex(9),
        randomSeed: 5,
      );
      engine.setAim(angleDeg: 27, force: 0.92);
      engine.isFlowing = true;

      for (var i = 0; i < 360; i++) {
        engine.step(1 / 60);
        if (engine.isWon) break;
      }

      expect(engine.isWon, isTrue);
      expect(engine.bowlHits, greaterThan(40));
    });

    test('Level 10 swinging curtain oscillates vertically', () {
      final engine = PhysicsEngine(level: LevelCatalog.forCampaignIndex(10));
      final y0 = engine.activeDeflectors.first.$2.dy;
      for (var i = 0; i < 45; i++) {
        engine.step(1 / 60);
      }
      final y1 = engine.activeDeflectors.first.$2.dy;
      expect((y1 - y0).abs(), greaterThan(30.0));
    });
  });
}
