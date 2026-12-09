import 'dart:convert';

import '../data/level_code.dart';
import '../models/game_models.dart';
import 'studio_level.dart';

/// Result of decoding a studio / lab share code.
class StudioDecodeResult {
  const StudioDecodeResult._({this.level, this.error, this.warnings = const []});
  const StudioDecodeResult.ok(StudioLevel level, {List<String> warnings = const []})
      : this._(level: level, warnings: warnings);
  const StudioDecodeResult.err(String error) : this._(error: error);

  final StudioLevel? level;
  final String? error;
  final List<String> warnings;
  bool get isOk => level != null;
}

/// Versioned Level Studio codec (`SPLASH2:`) with `SPLASH1:` import bridge.
class StudioCodec {
  StudioCodec._();

  static const String prefixV2 = 'SPLASH2:';
  static const int schemaVersion = 2;
  static const int maxPayloadBytes = 12 * 1024;

  /// Encode a verified-capable draft as `SPLASH2:`.
  static String encode(StudioLevel level) {
    final map = <String, dynamic>{
      'v': schemaVersion,
      ...level.toJson(),
    };
    final bytes = utf8.encode(jsonEncode(map));
    return '$prefixV2${base64UrlEncode(bytes)}';
  }

  /// Decode `SPLASH2:` or legacy `SPLASH1:` into a [StudioLevel].
  static StudioDecodeResult decode(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const StudioDecodeResult.err('Paste a Splash! level code to begin.');
    }
    if (trimmed.startsWith('SPLASH') &&
        !trimmed.startsWith(prefixV2) &&
        !trimmed.startsWith(LevelShareCodec.prefix)) {
      return const StudioDecodeResult.err(
        'This level code is from a newer Splash! version. Update the app to play it.',
      );
    }
    if (trimmed.startsWith(LevelShareCodec.prefix)) {
      return _fromSplash1(trimmed);
    }
    if (!trimmed.startsWith(prefixV2)) {
      return const StudioDecodeResult.err(
        'That doesn’t look like a Splash! level code.',
      );
    }
    try {
      final b64 = trimmed.substring(prefixV2.length);
      final bytes = base64Url.decode(b64);
      if (bytes.length > maxPayloadBytes) {
        return const StudioDecodeResult.err(
          'That level code is too large to import safely.',
        );
      }
      final map =
          jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final v = (map['v'] as num?)?.toInt() ?? 0;
      if (v != schemaVersion) {
        return const StudioDecodeResult.err(
          'This level code is from a newer Splash! version. Update the app to play it.',
        );
      }
      // Guard object spam before parse.
      final objs = map['objs'];
      if (objs is List && objs.length > StudioLevel.maxObjects * 2) {
        return const StudioDecodeResult.err(
          'That level has too many objects and was rejected.',
        );
      }
      final level = StudioLevel.fromJson(map);
      final warnings = <String>[
        if (level.unknownKinds.isNotEmpty)
          'Some gadgets were skipped (unknown types: ${level.unknownKinds.join(', ')}).',
      ];
      return StudioDecodeResult.ok(level, warnings: warnings);
    } catch (_) {
      return const StudioDecodeResult.err(
        'That level code looks damaged. Ask the author to send it again.',
      );
    }
  }

  static StudioDecodeResult _fromSplash1(String raw) {
    final setup = LevelShareCodec.tryDecode(raw);
    if (setup == null) {
      return const StudioDecodeResult.err(
        'That classic lab code could not be read.',
      );
    }
    final objs = <StudioObject>[];
    var i = 0;
    for (final b in setup.bumpers) {
      if (objs.length >= StudioLevel.maxObjects) break;
      objs.add(
        StudioObject(
          id: 'b$i',
          kind: StudioObjectKind.bumper,
          x: b.center.dx,
          y: b.center.dy,
          radius: b.radius,
        ),
      );
      i++;
    }
    for (final m in setup.mirrors) {
      if (objs.length >= StudioLevel.maxObjects) break;
      objs.add(
        StudioObject(
          id: 'm$i',
          kind: StudioObjectKind.mirror,
          x: m.start.dx,
          y: m.start.dy,
          x2: m.end.dx,
          y2: m.end.dy,
        ),
      );
      i++;
    }
    return StudioDecodeResult.ok(
      StudioLevel(
        id: 'import_v1_${setup.worldIndex}',
        name: 'Classic Lab ${setup.worldIndex}',
        emoji: '🧪',
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
        physics: setup.physics,
        scene: LevelScene.bathroom,
        targetKind: TargetKind.toilet,
        objects: objs,
        verified: false,
      ),
      warnings: const ['Imported classic SPLASH1: lab code.'],
    );
  }
}
