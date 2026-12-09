import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/aim/aim_scheme.dart';
import 'package:splash_arcade/aim/assist_profile.dart';
import 'package:splash_arcade/aim/slingshot_math.dart';
import 'package:splash_arcade/engine/physics_engine.dart';
import 'package:splash_arcade/models/game_models.dart';

void main() {
  group('AimScheme migration', () {
    test('new installs default to slingshot', () {
      expect(
        migrateAimScheme(
          hasExistingSave: false,
          storedAimSchemeId: null,
          joystickAim: false,
          touchAnywhereAim: true,
        ),
        AimScheme.slingshot,
      );
    });

    test('legacy joystick / tap flags map correctly', () {
      expect(
        migrateAimScheme(
          hasExistingSave: true,
          storedAimSchemeId: null,
          joystickAim: true,
          touchAnywhereAim: true,
        ),
        AimScheme.joystick,
      );
      expect(
        migrateAimScheme(
          hasExistingSave: true,
          storedAimSchemeId: null,
          joystickAim: false,
          touchAnywhereAim: true,
        ),
        AimScheme.tapToAim,
      );
      expect(
        migrateAimScheme(
          hasExistingSave: true,
          storedAimSchemeId: null,
          joystickAim: false,
          touchAnywhereAim: false,
        ),
        AimScheme.knob,
      );
    });

    test('stored aimScheme wins over legacy flags', () {
      expect(
        migrateAimScheme(
          hasExistingSave: true,
          storedAimSchemeId: 'slingshot',
          joystickAim: true,
          touchAnywhereAim: true,
        ),
        AimScheme.slingshot,
      );
    });
  });

  group('slingshot math', () {
    test('pull back maps to forward aim with soft force', () {
      final result = slingshotAimFromDrag(
        dragStart: const Offset(200, 400),
        dragCurrent: const Offset(120, 460),
        aimSnap: false,
      );
      expect(result.force, greaterThanOrEqualTo(WorldMetrics.minForce));
      expect(result.force, lessThanOrEqualTo(WorldMetrics.maxForce));
      expect(result.angleDeg, inInclusiveRange(
        WorldMetrics.minAngleDeg,
        WorldMetrics.maxAngleDeg,
      ));
      // Pulled left/down → shot should aim roughly right/up (positive dx).
      expect(result.forceRatio, greaterThan(0));
    });

    test('aimSnap detents near 45°', () {
      // Construct a pull that would aim near 45°.
      final result = slingshotAimFromDrag(
        dragStart: const Offset(200, 400),
        dragCurrent: const Offset(200 - 80, 400 + 80),
        aimSnap: true,
      );
      expect(result.snapped || (result.angleDeg - 45).abs() < 8, isTrue);
    });

    test('force tick quarters cross at 25% steps', () {
      expect(
        crossedForceTicks(previousRatio: 0.1, nextRatio: 0.3),
        [1],
      );
      expect(
        crossedForceTicks(previousRatio: 0.2, nextRatio: 0.9),
        [1, 2, 3],
      );
    });

    test('slingshot zone is left 72%', () {
      expect(isInSlingshotZone(const Offset(500, 200)), isTrue);
      expect(isInSlingshotZone(const Offset(700, 200)), isTrue);
      expect(isInSlingshotZone(const Offset(800, 200)), isFalse);
    });
  });

  group('stable aim nozzle', () {
    test('aimNozzleOrigin stays fixed while sway advances', () {
      final engine = PhysicsEngine(
        level: const LevelConfig(
          index: 1,
          title: 'T',
          subtitle: 'S',
          physics: PhysicsParams(
            density: 1,
            thrust: 1,
            spread: 0.1,
            grogginess: 1.0,
          ),
        ),
      );
      engine.setAim(angleDeg: 30, force: 0.5);
      engine.step(1 / 60);
      engine.step(1 / 60);
      final a1 = engine.aimNozzleOrigin;
      engine.step(1 / 30);
      final a2 = engine.aimNozzleOrigin;
      expect(a1.dx, closeTo(a2.dx, 1e-9));
      expect(a1.dy, closeTo(a2.dy, 1e-9));
    });

    test('sight stub stays locked across sway steps', () {
      final engine = PhysicsEngine(
        level: const LevelConfig(
          index: 1,
          title: 'T',
          subtitle: 'S',
          physics: PhysicsParams(
            density: 1,
            thrust: 1,
            spread: 0.1,
            grogginess: 1.0,
          ),
        ),
      );
      engine.setAim(angleDeg: 42, force: 0.7);
      engine.step(1 / 60);
      final s1 = engine.computeSightStub(steps: 10, totalTime: 0.85);
      engine.step(1 / 20);
      final s2 = engine.computeSightStub(steps: 10, totalTime: 0.85);
      expect(s1.length, s2.length);
      for (var i = 0; i < s1.length; i++) {
        expect(s1[i].dx, closeTo(s2[i].dx, 1e-6));
        expect(s1[i].dy, closeTo(s2[i].dy, 1e-6));
      }
    });
  });

  group('AssistProfile', () {
    test('scales level config without mutating baseline constants', () {
      const base = LevelConfig(
        index: 1,
        title: 'T',
        subtitle: 'S',
        physics: PhysicsParams(density: 1, thrust: 1, spread: 0.1),
        patienceDrainPerSec: 5.0,
        bowlHalfWidth: 40,
        maxMessDrops: 40,
        secondaryTargetHalfWidth: 20,
      );
      final assisted = AssistProfile.relaxed.applyTo(base);
      expect(assisted.patienceDrainPerSec, closeTo(2.5, 1e-9));
      expect(assisted.bowlHalfWidth, closeTo(46.0, 1e-9));
      expect(assisted.maxMessDrops, 50);
      expect(assisted.secondaryTargetHalfWidth, closeTo(23.0, 1e-9));
      expect(base.patienceDrainPerSec, 5.0);
      expect(AssistProfile.relaxed.capStars(3), 2);
      expect(AssistProfile.relaxed.capStars(1), 1);
    });
  });

  group('hint fallback', () {
    test('uses solver when no blocking gadgets', () {
      const level = LevelConfig(
        index: 1,
        title: 'T',
        subtitle: 'S',
        physics: PhysicsParams(density: 1, thrust: 1, spread: 0.1),
      );
      final d = decideHintArc(level: level);
      expect(d?.source, HintArcSource.solver);
    });

    test('falls back to saved arc for portal stages', () {
      const level = LevelConfig(
        index: 31,
        title: 'Portal',
        subtitle: 'Warp',
        physics: PhysicsParams(density: 1, thrust: 1, spread: 0.1),
        portals: [
          PortalPair(entry: Offset(100, 100), exit: Offset(400, 200)),
        ],
      );
      expect(decideHintArc(level: level), isNull);
      final saved = [
        [100.0, 200.0],
        [200.0, 180.0],
        [300.0, 160.0],
      ];
      final d = decideHintArc(level: level, savedBestArc: saved);
      expect(d?.source, HintArcSource.savedBest);
      expect(d?.savedArc, saved);
    });
  });
}
