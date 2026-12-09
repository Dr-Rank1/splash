import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/challenge/challenge_codec.dart';
import 'package:splash_arcade/data/level_code.dart';
import 'package:splash_arcade/models/game_models.dart';
import 'package:splash_arcade/studio/studio_codec.dart';
import 'package:splash_arcade/studio/studio_level.dart';

void main() {
  group('Codecs SPLASH1 / SPLASH2 / SPLASHC1', () {
    test('SPLASH1 round-trip', () {
      final code = LevelShareCodec.encode(
        worldIndex: 3,
        physics: const PhysicsParams(density: 1.1, thrust: 1.0, spread: 0.2),
        bumpers: const [
          BumpCircle(center: Offset(400, 300), radius: 24),
        ],
      );
      expect(code.startsWith('SPLASH1:'), isTrue);
      final decoded = LevelShareCodec.tryDecode(code);
      expect(decoded, isNotNull);
      expect(decoded!.worldIndex, 3);
      expect(decoded.physics.density, closeTo(1.1, 0.01));
      expect(decoded.bumpers, hasLength(1));
    });

    test('SPLASH2 round-trip', () {
      final level = StudioLevel.blank(id: 'x', name: 'Pier', emoji: '🚤')
          .copyWith(
        objects: const [
          StudioObject(
            id: 'b1',
            kind: StudioObjectKind.bumper,
            x: 400,
            y: 280,
            radius: 24,
          ),
        ],
        scene: LevelScene.pier,
        verified: true,
      );
      final code = StudioCodec.encode(level);
      expect(code.startsWith(StudioCodec.prefixV2), isTrue);
      final back = StudioCodec.decode(code);
      expect(back.isOk, isTrue);
      expect(back.level!.name, 'Pier');
      expect(back.level!.objects, hasLength(1));
      expect(back.level!.scene, LevelScene.pier);
    });

    test('SPLASHC1 round-trip', () {
      final invite = ChallengeInvite(
        displayName: 'Ada',
        levelIndex: 5,
        mode: 'stage',
        seed: 99,
        score: 1400,
        timeSec: 18.5,
        accuracy: 0.88,
      );
      final code = invite.encode();
      expect(code.startsWith('SPLASHC1:'), isTrue);
      final back = ChallengeInvite.decode(code);
      expect(back.isOk, isTrue);
      expect(back.invite!.displayName, 'Ada');
      expect(back.invite!.levelIndex, 5);
      expect(back.invite!.score, 1400);
      expect(back.invite!.seed, 99);
    });

    test('rejects wrong prefixes', () {
      expect(LevelShareCodec.tryDecode('SPLASH2:nope'), isNull);
      expect(StudioCodec.decode('SPLASH9:nope').isOk, isFalse);
      expect(ChallengeInvite.decode('HELLO:abc').isOk, isFalse);
    });
  });
}
