import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/challenge/challenge_codec.dart';
import 'package:splash_arcade/data/levels.dart';
import 'package:splash_arcade/engine/physics_engine.dart';
import 'package:splash_arcade/ghost/input_tape.dart';

void main() {
  group('ChallengeInvite codec', () {
    test('round-trips SPLASHC1 payload', () {
      final invite = ChallengeInvite(
        mode: 'stage',
        levelIndex: 3,
        seed: 3010,
        score: 2400,
        timeSec: 14.25,
        accuracy: 0.91,
        displayName: 'Ian',
      );
      final encoded = invite.encode();
      expect(encoded.startsWith(ChallengeInvite.prefix), isTrue);
      final decoded = ChallengeInvite.decode(encoded);
      expect(decoded.isOk, isTrue);
      final out = decoded.invite!;
      expect(out.mode, 'stage');
      expect(out.levelIndex, 3);
      expect(out.seed, 3010);
      expect(out.score, 2400);
      expect(out.timeSec, closeTo(14.25, 0.01));
      expect(out.accuracy, closeTo(0.91, 0.001));
      expect(out.displayName, 'Ian');
    });

    test('rejects unknown version with friendly message', () {
      final v99 = ChallengeInvite(
        mode: 'stage',
        levelIndex: 1,
        seed: 1,
        score: 1,
        timeSec: 1,
        accuracy: 0.5,
        displayName: 'X',
        version: 99,
      );
      final unknown = ChallengeInvite.decode(v99.encode());
      expect(unknown.isOk, isFalse);
      expect(unknown.error, contains('newer'));

      final result = ChallengeInvite.decode('SPLASHC2:abc');
      expect(result.isOk, isFalse);
      expect(result.error, contains('newer'));

      final bad = ChallengeInvite.decode('${ChallengeInvite.prefix}%%%');
      expect(bad.isOk, isFalse);
      expect(bad.error, isNotNull);

      expect(ChallengeInvite.decode('').isOk, isFalse);
      expect(ChallengeInvite.decode('HELLO:world').isOk, isFalse);
    });

    test('clamps out-of-range fields', () {
      final invite = ChallengeInvite(
        mode: 'stage',
        levelIndex: 99999,
        seed: -5,
        score: -10,
        timeSec: 9999,
        accuracy: 4.0,
        displayName: '!!!bad@@@name_that_is_way_too_long_for_the_limit',
      );
      final out = ChallengeInvite.decode(invite.encode()).invite!;
      expect(out.levelIndex, lessThanOrEqualTo(999));
      expect(out.accuracy, lessThanOrEqualTo(1.0));
      expect(out.timeSec, lessThanOrEqualTo(600));
      expect(out.displayName.length, lessThanOrEqualTo(ChallengeInvite.maxNameLen));
    });
  });

  group('GhostTape', () {
    test('encode/decode round trip under 2KB', () {
      final rec = InputRecorder(seed: 42);
      for (var i = 0; i < 40; i++) {
        rec.aim(tSec: i * 0.05, angleDeg: 20 + i * 0.4, force: 0.4 + i * 0.01);
      }
      rec.flow(tSec: 0.2, on: true);
      rec.lid(tSec: 0.5, open: true);
      rec.supply(tSec: 1.0, kindIndex: 0);
      final tape = rec.finish(
        levelIndex: 2,
        elapsedSec: 12.5,
        won: true,
        accuracy: 0.8,
        score: 1800,
      );
      expect(tape.encodedByteLength, lessThanOrEqualTo(GhostTape.maxEncodedBytes));
      final round = GhostTape.tryDecode(tape.encode());
      expect(round, isNotNull);
      expect(round!.events.length, tape.events.length);
      expect(round.seed, 42);
    });

    test('oldest-first eviction under total cap', () {
      var store = <int, String>{};
      for (var i = 1; i <= 30; i++) {
        final rec = InputRecorder(seed: i);
        rec.flow(tSec: 0, on: true);
        // Pad events so each tape is sizeable.
        for (var j = 0; j < 80; j++) {
          rec.aim(tSec: j * 0.1, angleDeg: 10.0 + j, force: 0.5);
        }
        final tape = GhostTape(
          levelIndex: i,
          seed: i,
          elapsedSec: 10,
          won: true,
          accuracy: 0.7,
          score: 1000,
          events: rec.finish(
            levelIndex: i,
            elapsedSec: 10,
            won: true,
            accuracy: 0.7,
            score: 1000,
          ).events,
          savedAtMs: i * 1000,
        );
        store = GhostTape.storeEncoded(store, tape);
      }
      final total = store.values.fold<int>(0, (a, b) => a + b.length);
      expect(total, lessThanOrEqualTo(GhostTape.maxTotalEncodedBytes));
      // Oldest (low savedAtMs) should be gone first.
      expect(store.containsKey(1), isFalse);
    });
  });

  group('Ghost re-sim determinism', () {
    test('recorded inputs reproduce telemetry on second engine', () {
      final level = LevelCatalog.forCampaignIndex(1).copyWith(
        patienceDrainPerSec: 0,
        maxMessDrops: 9999,
      );
      const seed = 997 + 13;
      final live = PhysicsEngine(level: level, randomSeed: seed);
      final rec = InputRecorder(seed: seed);

      live.setAim(angleDeg: 36, force: 0.7);
      rec.aim(tSec: 0, angleDeg: 36, force: 0.7);
      live.isFlowing = true;
      rec.flow(tSec: 0, on: true);
      if (!live.lidOpen) {
        live.toggleLid();
        rec.lid(tSec: 0, open: true);
      }

      const steps = 180; // 3s @ 60Hz
      for (var i = 0; i < steps; i++) {
        live.step(1 / 60);
        if (i == 60) {
          live.setAim(angleDeg: 40, force: 0.8);
          rec.aim(tSec: live.elapsedSec, angleDeg: 40, force: 0.8);
        }
      }
      final tape = rec.finish(
        levelIndex: 1,
        elapsedSec: live.elapsedSec,
        won: live.isWon,
        accuracy: live.accuracy,
        score: 0,
      );

      final ghost = PhysicsEngine(level: level, randomSeed: seed);
      final driver = GhostDriver(
        tape: tape,
        applyAim: (a, f) => ghost.setAim(angleDeg: a, force: f),
        applyFlow: (on) => ghost.isFlowing = on,
        applyLid: (open) {
          if (ghost.lidOpen != open) ghost.toggleLid();
        },
        applySupply: (_) {},
        step: ghost.step,
      );
      for (var i = 0; i < steps; i++) {
        driver.update(1 / 60);
      }

      expect(ghost.elapsedSec, closeTo(live.elapsedSec, 1e-6));
      expect(ghost.bowlFill, closeTo(live.bowlFill, 1e-6));
      expect(ghost.messRatio, closeTo(live.messRatio, 1e-6));
      expect(ghost.aimAngleDeg, closeTo(live.aimAngleDeg, 0.6));
      expect(ghost.isFlowing, live.isFlowing);
      expect(ghost.lidOpen, live.lidOpen);
    });
  });

  group('TimeAttackPar', () {
    test('medal thresholds from 3-star time', () {
      expect(TimeAttackPar.medalFor(17.9), 3);
      expect(TimeAttackPar.medalFor(20), 2);
      expect(TimeAttackPar.medalFor(26), 1);
      expect(TimeAttackPar.medalFor(40), 0);
    });
  });
}
