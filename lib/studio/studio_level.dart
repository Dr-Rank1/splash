import 'dart:ui';

import '../models/game_models.dart';

/// Palette / placed object kinds supported by Level Studio.
enum StudioObjectKind {
  bumper,
  mirror,
  bouncePad,
  splitter,
  slowMo,
  windTunnel,
  gravityFlip,
  propDuck,
  propCup,
  propBall,
  propSeesaw,
}

/// One editable object in a [StudioLevel] draft.
class StudioObject {
  const StudioObject({
    required this.id,
    required this.kind,
    required this.x,
    required this.y,
    this.x2,
    this.y2,
    this.radius = 24,
    this.rotationDeg = 0,
    this.scale = 1,
    this.w = 80,
    this.h = 48,
  });

  final String id;
  final StudioObjectKind kind;
  final double x;
  final double y;
  final double? x2;
  final double? y2;
  final double radius;
  final double rotationDeg;
  final double scale;
  final double w;
  final double h;

  StudioObject copyWith({
    double? x,
    double? y,
    double? x2,
    double? y2,
    double? radius,
    double? rotationDeg,
    double? scale,
    double? w,
    double? h,
  }) {
    return StudioObject(
      id: id,
      kind: kind,
      x: x ?? this.x,
      y: y ?? this.y,
      x2: x2 ?? this.x2,
      y2: y2 ?? this.y2,
      radius: radius ?? this.radius,
      rotationDeg: rotationDeg ?? this.rotationDeg,
      scale: scale ?? this.scale,
      w: w ?? this.w,
      h: h ?? this.h,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'k': kind.name,
        'x': x.round(),
        'y': y.round(),
        if (x2 != null) 'x2': x2!.round(),
        if (y2 != null) 'y2': y2!.round(),
        'r': radius.round(),
        'rot': rotationDeg.round(),
        'sc': double.parse(scale.toStringAsFixed(2)),
        'w': w.round(),
        'h': h.round(),
      };

  static StudioObject? tryFromJson(Map<String, dynamic> map, {String? warnKind}) {
    final kindName = map['k'] as String?;
    final kind = StudioObjectKind.values
        .where((e) => e.name == kindName)
        .firstOrNull;
    if (kind == null) return null;
    final x2n = (map['x2'] as num?)?.toDouble();
    final y2n = (map['y2'] as num?)?.toDouble();
    return StudioObject(
      id: (map['id'] as String?) ?? 'o${map.hashCode}',
      kind: kind,
      x: ((map['x'] as num?)?.toDouble() ?? 400).clamp(40, 960),
      y: ((map['y'] as num?)?.toDouble() ?? 280).clamp(40, 520),
      x2: x2n?.clamp(40.0, 960.0),
      y2: y2n?.clamp(40.0, 520.0),
      radius: ((map['r'] as num?)?.toDouble() ?? 24).clamp(12, 80),
      rotationDeg: ((map['rot'] as num?)?.toDouble() ?? 0).clamp(-180, 180),
      scale: ((map['sc'] as num?)?.toDouble() ?? 1).clamp(0.5, 2.5),
      w: ((map['w'] as num?)?.toDouble() ?? 80).clamp(24, 220),
      h: ((map['h'] as num?)?.toDouble() ?? 48).clamp(16, 160),
    );
  }

  Offset get center => Offset(x, y);

  bool hitTest(Offset world, {double pad = 18}) {
    switch (kind) {
      case StudioObjectKind.mirror:
        final a = Offset(x, y);
        final b = Offset(x2 ?? x + 80, y2 ?? y);
        return _distToSegment(world, a, b) <= pad;
      case StudioObjectKind.windTunnel:
      case StudioObjectKind.gravityFlip:
        final rect = Rect.fromCenter(center: center, width: w, height: h);
        return rect.inflate(pad / 2).contains(world);
      default:
        return (world - center).distance <= radius * scale + pad;
    }
  }

  static double _distToSegment(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final t = ((p - a).dx * ab.dx + (p - a).dy * ab.dy) /
        (ab.distanceSquared == 0 ? 1 : ab.distanceSquared);
    final clamped = t.clamp(0.0, 1.0);
    final proj = a + ab * clamped;
    return (p - proj).distance;
  }
}

/// Authorable level draft for Level Studio.
class StudioLevel {
  const StudioLevel({
    required this.id,
    required this.name,
    required this.emoji,
    required this.updatedAtMs,
    required this.physics,
    required this.scene,
    required this.targetKind,
    required this.objects,
    this.toiletX = 720,
    this.bowlRimY = 382,
    this.bowlHalfWidth = 46,
    this.verified = false,
    this.verifyTape,
    this.authorName = 'Player',
    this.unknownKinds = const [],
  });

  static const int maxObjects = 24;
  static const int snapGrid = 10;
  static const int maxNameLen = 24;

  final String id;
  final String name;
  final String emoji;
  final int updatedAtMs;
  final PhysicsParams physics;
  final LevelScene scene;
  final TargetKind targetKind;
  final List<StudioObject> objects;
  final double toiletX;
  final double bowlRimY;
  final double bowlHalfWidth;
  final bool verified;
  final String? verifyTape;
  final String authorName;

  /// Kinds skipped on import (unknown gadget versions).
  final List<String> unknownKinds;

  int get objectCount => objects.length;
  bool get atObjectCap => objects.length >= maxObjects;

  StudioLevel copyWith({
    String? name,
    String? emoji,
    int? updatedAtMs,
    PhysicsParams? physics,
    LevelScene? scene,
    TargetKind? targetKind,
    List<StudioObject>? objects,
    double? toiletX,
    double? bowlRimY,
    double? bowlHalfWidth,
    bool? verified,
    Object? verifyTape = _unset,
    String? authorName,
    List<String>? unknownKinds,
  }) {
    return StudioLevel(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      physics: physics ?? this.physics,
      scene: scene ?? this.scene,
      targetKind: targetKind ?? this.targetKind,
      objects: objects ?? this.objects,
      toiletX: toiletX ?? this.toiletX,
      bowlRimY: bowlRimY ?? this.bowlRimY,
      bowlHalfWidth: bowlHalfWidth ?? this.bowlHalfWidth,
      verified: verified ?? this.verified,
      verifyTape:
          identical(verifyTape, _unset) ? this.verifyTape : verifyTape as String?,
      authorName: authorName ?? this.authorName,
      unknownKinds: unknownKinds ?? this.unknownKinds,
    );
  }

  static const _unset = Object();

  factory StudioLevel.blank({
    required String id,
    String name = 'Untitled',
    String emoji = '🚽',
    String authorName = 'Player',
  }) {
    return StudioLevel(
      id: id,
      name: name,
      emoji: emoji,
      updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      physics: const PhysicsParams(density: 1.0, thrust: 1.0, spread: 0.12),
      scene: LevelScene.bathroom,
      targetKind: TargetKind.toilet,
      objects: const [],
      authorName: authorName,
    );
  }

  static double snap(double v) =>
      (v / snapGrid).roundToDouble() * snapGrid;

  /// Build a playable [LevelConfig]. [testPlay] uses infinite resources.
  LevelConfig toLevelConfig({required bool testPlay}) {
    final bumpers = <BumpCircle>[];
    final mirrors = <BounceSurface>[];
    final pads = <BouncePad>[];
    final prisms = <SplitterPrism>[];
    final slows = <SlowMoBubbleZone>[];
    final tunnels = <WindTunnel>[];
    final flips = <GravityFlipStrip>[];
    final props = <PhysicsPropSpec>[];

    for (final o in objects) {
      switch (o.kind) {
        case StudioObjectKind.bumper:
          bumpers.add(
            BumpCircle(
              center: Offset(o.x, o.y),
              radius: o.radius * o.scale,
            ),
          );
        case StudioObjectKind.mirror:
          mirrors.add(
            BounceSurface(
              start: Offset(o.x, o.y),
              end: Offset(o.x2 ?? o.x + 80, o.y2 ?? o.y),
              restitution: 0.88,
              label: 'Bank Mirror',
            ),
          );
        case StudioObjectKind.bouncePad:
          pads.add(
            BouncePad(center: Offset(o.x, o.y), radius: o.radius * o.scale),
          );
        case StudioObjectKind.splitter:
          prisms.add(
            SplitterPrism(center: Offset(o.x, o.y), radius: o.radius * o.scale),
          );
        case StudioObjectKind.slowMo:
          slows.add(
            SlowMoBubbleZone(
              center: Offset(o.x, o.y),
              radius: o.radius * o.scale,
            ),
          );
        case StudioObjectKind.windTunnel:
          tunnels.add(
            WindTunnel(
              rect: Rect.fromCenter(
                center: Offset(o.x, o.y),
                width: o.w * o.scale,
                height: o.h * o.scale,
              ),
            ),
          );
        case StudioObjectKind.gravityFlip:
          flips.add(
            GravityFlipStrip(
              rect: Rect.fromCenter(
                center: Offset(o.x, o.y),
                width: o.w * o.scale,
                height: o.h * o.scale,
              ),
            ),
          );
        case StudioObjectKind.propDuck:
          props.add(
            PhysicsPropSpec(
              kind: PhysicsPropKind.rubberDuck,
              center: Offset(o.x, o.y),
              angle: o.rotationDeg * 3.14159 / 180,
            ),
          );
        case StudioObjectKind.propCup:
          props.add(
            PhysicsPropSpec(
              kind: PhysicsPropKind.cup,
              center: Offset(o.x, o.y),
              angle: o.rotationDeg * 3.14159 / 180,
            ),
          );
        case StudioObjectKind.propBall:
          props.add(
            PhysicsPropSpec(
              kind: PhysicsPropKind.beachBall,
              center: Offset(o.x, o.y),
              radius: 18 * o.scale,
            ),
          );
        case StudioObjectKind.propSeesaw:
          props.add(
            PhysicsPropSpec(
              kind: PhysicsPropKind.seesaw,
              center: Offset(o.x, o.y),
              angle: o.rotationDeg * 3.14159 / 180,
            ),
          );
      }
    }

    return LevelConfig(
      index: 9001,
      title: name,
      subtitle: 'Level Studio',
      physics: physics,
      scene: scene,
      targetKind: targetKind,
      toiletX: toiletX,
      bowlRimY: bowlRimY,
      bowlHalfWidth: bowlHalfWidth,
      bumpers: bumpers,
      deflectors: mirrors,
      bouncePads: pads,
      splitterPrisms: prisms,
      slowMoZones: slows,
      windTunnels: tunnels,
      gravityFlipStrips: flips,
      physicsProps: props,
      patienceDrainPerSec: testPlay ? 0 : 5.2,
      bladderCapacity: testPlay ? 50 : 1.65,
      maxMessDrops: testPlay ? 999999 : 56,
      targetBowlDrops: testPlay ? 999999 : 85,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'updatedAtMs': updatedAtMs,
        'scene': scene.name,
        'target': targetKind.name,
        'toiletX': toiletX.round(),
        'bowlRimY': bowlRimY.round(),
        'bowlHalfWidth': bowlHalfWidth.round(),
        'phys': {
          'd': physics.density,
          't': physics.thrust,
          's': physics.spread,
          'dr': physics.draft,
          'g': physics.grogginess,
        },
        'objs': [for (final o in objects) o.toJson()],
        'verified': verified,
        if (verifyTape != null) 'tape': verifyTape,
        'author': authorName,
      };

  static StudioLevel fromJson(Map<String, dynamic> map) {
    final unknown = <String>[];
    final objs = <StudioObject>[];
    for (final raw in (map['objs'] as List<dynamic>?) ?? const []) {
      if (raw is! Map) continue;
      final m = Map<String, dynamic>.from(raw);
      final kindName = m['k'] as String?;
      final parsed = StudioObject.tryFromJson(m);
      if (parsed == null) {
        if (kindName != null) unknown.add(kindName);
        continue;
      }
      if (objs.length < maxObjects) objs.add(parsed);
    }
    final phys = (map['phys'] as Map<String, dynamic>?) ?? {};
    final sceneName = map['scene'] as String?;
    final targetName = map['target'] as String?;
    return StudioLevel(
      id: (map['id'] as String?) ?? 'lvl_${map.hashCode}',
      name: _sanitizeName(map['name'] as String?),
      emoji: _sanitizeEmoji(map['emoji'] as String?),
      updatedAtMs: ((map['updatedAtMs'] as num?)?.toInt() ?? 0)
          .clamp(0, 4102444800000),
      physics: PhysicsParams(
        density: ((phys['d'] as num?)?.toDouble() ?? 1).clamp(0.4, 2.0),
        thrust: ((phys['t'] as num?)?.toDouble() ?? 1).clamp(0.5, 1.8),
        spread: ((phys['s'] as num?)?.toDouble() ?? 0.12).clamp(0.0, 0.9),
        draft: ((phys['dr'] as num?)?.toDouble() ?? 0).clamp(-0.9, 0.9),
        grogginess: ((phys['g'] as num?)?.toDouble() ?? 0).clamp(0.0, 1.0),
      ),
      scene: LevelScene.values
              .where((s) => s.name == sceneName)
              .firstOrNull ??
          LevelScene.bathroom,
      targetKind: TargetKind.values
              .where((t) => t.name == targetName)
              .firstOrNull ??
          TargetKind.toilet,
      objects: objs,
      toiletX: ((map['toiletX'] as num?)?.toDouble() ?? 720).clamp(400, 900),
      bowlRimY: ((map['bowlRimY'] as num?)?.toDouble() ?? 382).clamp(200, 500),
      bowlHalfWidth:
          ((map['bowlHalfWidth'] as num?)?.toDouble() ?? 46).clamp(28, 80),
      verified: map['verified'] == true,
      verifyTape: map['tape'] as String?,
      authorName: PlayerProgress.sanitizeDisplayName(
        (map['author'] as String?) ?? 'Player',
      ),
      unknownKinds: unknown,
    );
  }

  static String _sanitizeName(String? raw) {
    final t = (raw ?? 'Untitled').trim();
    if (t.isEmpty) return 'Untitled';
    return t.length <= maxNameLen ? t : t.substring(0, maxNameLen);
  }

  static String _sanitizeEmoji(String? raw) {
    final t = (raw ?? '🚽').trim();
    if (t.isEmpty) return '🚽';
    final runes = t.runes.take(2).toList();
    return String.fromCharCodes(runes);
  }
}
