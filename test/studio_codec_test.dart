import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/data/level_code.dart';
import 'package:splash_arcade/models/game_models.dart';
import 'package:splash_arcade/studio/studio_codec.dart';
import 'package:splash_arcade/studio/studio_history.dart';
import 'package:splash_arcade/studio/studio_level.dart';

void main() {
  group('StudioCodec', () {
    test('SPLASH2 round trip', () {
      final level = StudioLevel.blank(id: 'a', name: 'Dock Bounce', emoji: '🚤')
          .copyWith(
        objects: [
          const StudioObject(
            id: 'b1',
            kind: StudioObjectKind.bumper,
            x: 400,
            y: 280,
            radius: 26,
          ),
          const StudioObject(
            id: 'm1',
            kind: StudioObjectKind.mirror,
            x: 500,
            y: 200,
            x2: 580,
            y2: 260,
          ),
          const StudioObject(
            id: 'p1',
            kind: StudioObjectKind.bouncePad,
            x: 620,
            y: 320,
          ),
        ],
        scene: LevelScene.pier,
        targetKind: TargetKind.rowboat,
        verified: true,
        verifyTape: 'abc',
      );
      final encoded = StudioCodec.encode(level);
      expect(encoded.startsWith(StudioCodec.prefixV2), isTrue);
      final decoded = StudioCodec.decode(encoded);
      expect(decoded.isOk, isTrue);
      final out = decoded.level!;
      expect(out.name, 'Dock Bounce');
      expect(out.objects.length, 3);
      expect(out.scene, LevelScene.pier);
      expect(out.targetKind, TargetKind.rowboat);
      expect(out.verified, isTrue);
      expect(out.verifyTape, 'abc');
    });

    test('SPLASH1 still decodes into StudioLevel', () {
      final code = LevelShareCodec.encode(
        worldIndex: 3,
        physics: const PhysicsParams(density: 1.1, thrust: 1.0, spread: 0.2),
        bumpers: const [
          BumpCircle(center: Offset(400, 300), radius: 24),
        ],
        mirrors: const [
          BounceSurface(
            start: Offset(500, 200),
            end: Offset(560, 260),
            restitution: 0.88,
            label: 'Bank Mirror',
          ),
        ],
      );
      final decoded = StudioCodec.decode(code);
      expect(decoded.isOk, isTrue);
      expect(decoded.level!.objects.length, 2);
      expect(decoded.warnings, isNotEmpty);
    });

    test('rejects oversized / tampered / unknown version', () {
      expect(StudioCodec.decode('').isOk, isFalse);
      expect(StudioCodec.decode('HELLO').isOk, isFalse);
      expect(StudioCodec.decode('SPLASH9:abc').isOk, isFalse);
      expect(StudioCodec.decode('${StudioCodec.prefixV2}%%%').isOk, isFalse);

      final huge = StudioLevel.blank(id: 'h').copyWith(
        objects: [
          for (var i = 0; i < 80; i++)
            StudioObject(
              id: 'o$i',
              kind: StudioObjectKind.bumper,
              x: 300.0 + (i % 10) * 20,
              y: 200.0 + (i ~/ 10) * 20,
            ),
        ],
      );
      // Manually craft oversized objs list bypassing encode trim.
      final map = huge.toJson()..['v'] = 2;
      final forged =
          '${StudioCodec.prefixV2}${base64UrlEncode(utf8.encode(jsonEncode(map)))}';
      final rejected = StudioCodec.decode(forged);
      expect(rejected.isOk, isFalse);

      final v99 = StudioLevel.blank(id: 'x').toJson()..['v'] = 99;
      final unknown =
          '${StudioCodec.prefixV2}${base64UrlEncode(utf8.encode(jsonEncode(v99)))}';
      expect(StudioCodec.decode(unknown).error, contains('newer'));
    });

    test('unknown gadget kinds degrade with warning', () {
      final map = StudioLevel.blank(id: 'u').toJson()
        ..['v'] = 2
        ..['objs'] = [
          {'k': 'futureGadget', 'x': 400, 'y': 280},
          {
            'k': 'bumper',
            'id': 'ok',
            'x': 420,
            'y': 300,
            'r': 24,
            'rot': 0,
            'sc': 1,
            'w': 80,
            'h': 48,
          },
        ];
      final code =
          '${StudioCodec.prefixV2}${base64UrlEncode(utf8.encode(jsonEncode(map)))}';
      final decoded = StudioCodec.decode(code);
      expect(decoded.isOk, isTrue);
      expect(decoded.level!.objects.length, 1);
      expect(decoded.warnings.first, contains('futureGadget'));
    });
  });

  group('StudioHistory', () {
    test('undo and redo', () {
      final a = StudioLevel.blank(id: '1', name: 'A');
      final hist = StudioHistory(a);
      hist.commit(a.copyWith(name: 'B'));
      hist.commit(a.copyWith(name: 'C'));
      expect(hist.current.name, 'C');
      expect(hist.undo()!.name, 'B');
      expect(hist.undo()!.name, 'A');
      expect(hist.canUndo, isFalse);
      expect(hist.redo()!.name, 'B');
      expect(hist.redo()!.name, 'C');
    });
  });

  group('StudioLevel caps', () {
    test('object cap enforced in fromJson', () {
      final map = StudioLevel.blank(id: 'c').toJson()
        ..['objs'] = [
          for (var i = 0; i < 40; i++)
            {
              'k': 'bumper',
              'id': 'o$i',
              'x': 400,
              'y': 280,
              'r': 24,
              'rot': 0,
              'sc': 1,
              'w': 80,
              'h': 48,
            },
        ];
      final level = StudioLevel.fromJson(map);
      expect(level.objects.length, StudioLevel.maxObjects);
    });
  });
}
