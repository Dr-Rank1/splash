import 'dart:convert';
import 'dart:ui';

import '../models/game_models.dart';
import 'levels.dart';

/// Compact shareable level encoder/decoder for Physics Lab custom courses.
class LevelShareCodec {
  LevelShareCodec._();

  static const String prefix = 'SPLASH1:';

  static String encode({
    required int worldIndex,
    required PhysicsParams physics,
    List<BumpCircle> bumpers = const [],
    List<BounceSurface> mirrors = const [],
  }) {
    final map = <String, dynamic>{
      'w': worldIndex.clamp(1, LevelCatalog.allCampaignAndPuzzles.length),
      'd': double.parse(physics.density.toStringAsFixed(2)),
      't': double.parse(physics.thrust.toStringAsFixed(2)),
      's': double.parse(physics.spread.toStringAsFixed(2)),
      'dr': double.parse(physics.draft.toStringAsFixed(2)),
      'g': double.parse(physics.grogginess.toStringAsFixed(2)),
      if (bumpers.isNotEmpty)
        'b': [
          for (final b in bumpers)
            [b.center.dx.round(), b.center.dy.round(), b.radius.round()],
        ],
      if (mirrors.isNotEmpty)
        'm': [
          for (final m in mirrors)
            [
              m.start.dx.round(),
              m.start.dy.round(),
              m.end.dx.round(),
              m.end.dy.round(),
            ],
        ],
    };
    final bytes = utf8.encode(jsonEncode(map));
    return '$prefix${base64UrlEncode(bytes)}';
  }

  static CustomLabSetup? tryDecode(String raw) {
    final trimmed = raw.trim();
    if (!trimmed.startsWith(prefix)) return null;
    try {
      final b64 = trimmed.substring(prefix.length);
      final map = jsonDecode(utf8.decode(base64Url.decode(b64)))
          as Map<String, dynamic>;
      final world = ((map['w'] as num?)?.toInt() ?? 1)
          .clamp(1, LevelCatalog.allCampaignAndPuzzles.length);
      final physics = PhysicsParams(
        density: ((map['d'] as num?)?.toDouble() ?? 1.0).clamp(0.4, 2.0),
        thrust: ((map['t'] as num?)?.toDouble() ?? 1.0).clamp(0.5, 1.8),
        spread: ((map['s'] as num?)?.toDouble() ?? 0.12).clamp(0.0, 0.9),
        draft: ((map['dr'] as num?)?.toDouble() ?? 0.0).clamp(-0.9, 0.9),
        grogginess: ((map['g'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 1.0),
      );
      final bumpers = <BumpCircle>[];
      for (final item in (map['b'] as List<dynamic>?) ?? const []) {
        if (item is List && item.length >= 2) {
          bumpers.add(
            BumpCircle(
              center: Offset(
                (item[0] as num).toDouble().clamp(240, 880),
                (item[1] as num).toDouble().clamp(90, 440),
              ),
              radius: item.length >= 3
                  ? (item[2] as num).toDouble().clamp(16, 40)
                  : 24.0,
            ),
          );
        }
      }
      final mirrors = <BounceSurface>[];
      for (final item in (map['m'] as List<dynamic>?) ?? const []) {
        if (item is List && item.length >= 4) {
          mirrors.add(
            BounceSurface(
              start: Offset(
                (item[0] as num).toDouble().clamp(220, 900),
                (item[1] as num).toDouble().clamp(70, 440),
              ),
              end: Offset(
                (item[2] as num).toDouble().clamp(220, 900),
                (item[3] as num).toDouble().clamp(70, 440),
              ),
              restitution: 0.88,
              label: 'Bank Mirror',
            ),
          );
        }
      }
      return CustomLabSetup(
        worldIndex: world,
        physics: physics,
        bumpers: bumpers,
        mirrors: mirrors,
      );
    } catch (_) {
      return null;
    }
  }
}

class CustomLabSetup {
  const CustomLabSetup({
    required this.worldIndex,
    required this.physics,
    required this.bumpers,
    required this.mirrors,
  });

  final int worldIndex;
  final PhysicsParams physics;
  final List<BumpCircle> bumpers;
  final List<BounceSurface> mirrors;
}
