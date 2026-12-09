import 'studio_level.dart';

/// Local My Levels helpers (max 30 slots in PlayerProgress).
class MyLevels {
  MyLevels._();

  static const int maxSlots = 30;

  static List<StudioLevel> decodeList(List<Map<String, dynamic>> raw) {
    final out = <StudioLevel>[];
    for (final m in raw) {
      try {
        out.add(StudioLevel.fromJson(m));
      } catch (_) {
        // Skip corrupt slots.
      }
      if (out.length >= maxSlots) break;
    }
    return out;
  }

  static List<Map<String, dynamic>> encodeList(List<StudioLevel> levels) {
    return [
      for (final l in levels.take(maxSlots)) l.toJson(),
    ];
  }

  /// Upsert by id; newest-first; truncate to [maxSlots].
  static List<StudioLevel> upsert(List<StudioLevel> current, StudioLevel level) {
    final next = [
      level,
      ...current.where((e) => e.id != level.id),
    ];
    return next.take(maxSlots).toList(growable: false);
  }

  static List<StudioLevel> remove(List<StudioLevel> current, String id) {
    return [
      for (final e in current)
        if (e.id != id) e,
    ];
  }

  static List<StudioLevel> duplicate(List<StudioLevel> current, String id) {
    final src = current.where((e) => e.id == id).firstOrNull;
    if (src == null) return current;
    if (current.length >= maxSlots) return current;
    final copy = src.copyWith(
      name: '${src.name} copy',
      updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      verified: false,
      verifyTape: null,
    );
    // New id via blank factory pattern.
    final fresh = StudioLevel(
      id: 'lvl_${DateTime.now().millisecondsSinceEpoch}',
      name: copy.name,
      emoji: copy.emoji,
      updatedAtMs: copy.updatedAtMs,
      physics: copy.physics,
      scene: copy.scene,
      targetKind: copy.targetKind,
      objects: [
        for (final o in copy.objects)
          StudioObject(
            id: '${o.id}_c',
            kind: o.kind,
            x: o.x,
            y: o.y,
            x2: o.x2,
            y2: o.y2,
            radius: o.radius,
            rotationDeg: o.rotationDeg,
            scale: o.scale,
            w: o.w,
            h: o.h,
          ),
      ],
      toiletX: copy.toiletX,
      bowlRimY: copy.bowlRimY,
      bowlHalfWidth: copy.bowlHalfWidth,
      authorName: copy.authorName,
    );
    return upsert(current, fresh);
  }
}
