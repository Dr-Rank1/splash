import 'dart:convert';

/// Compact recorded input kinds for ghost re-simulation.
enum TapeEventKind {
  aim(0),
  flow(1),
  lid(2),
  supply(3);

  const TapeEventKind(this.code);
  final int code;

  static TapeEventKind? fromCode(int? c) {
    for (final k in TapeEventKind.values) {
      if (k.code == c) return k;
    }
    return null;
  }
}

/// One quantized input sample.
class TapeEvent {
  const TapeEvent({
    required this.tMs,
    required this.kind,
    this.a = 0,
    this.b = 0,
  });

  /// Milliseconds from attempt start (quantized to 16 ms steps on encode).
  final int tMs;
  final TapeEventKind kind;

  /// Aim: angle×2 (0.5°). Flow/lid: 0/1. Supply: SupplyKind index.
  final int a;

  /// Aim: force×100. Unused for others.
  final int b;

  List<int> toList() => [tMs, kind.code, a, b];

  static TapeEvent? fromList(List<dynamic> raw) {
    if (raw.length < 2) return null;
    final kind = TapeEventKind.fromCode((raw[1] as num?)?.toInt());
    if (kind == null) return null;
    return TapeEvent(
      tMs: ((raw[0] as num?)?.toInt() ?? 0).clamp(0, 600000),
      kind: kind,
      a: raw.length > 2 ? ((raw[2] as num?)?.toInt() ?? 0) : 0,
      b: raw.length > 3 ? ((raw[3] as num?)?.toInt() ?? 0) : 0,
    );
  }

  double get angleDeg => a / 2.0;
  double get force => b / 100.0;
  bool get flag => a != 0;
}

/// Best-run input tape for one stage (target ≤ 2 KB encoded).
class GhostTape {
  const GhostTape({
    required this.levelIndex,
    required this.seed,
    required this.elapsedSec,
    required this.won,
    required this.accuracy,
    required this.score,
    required this.events,
    required this.savedAtMs,
  });

  final int levelIndex;
  final int seed;
  final double elapsedSec;
  final bool won;
  final double accuracy;
  final int score;
  final List<TapeEvent> events;
  final int savedAtMs;

  static const int maxEncodedBytes = 2048;
  static const int maxTotalEncodedBytes = 40 * 1024;
  static const int schemaVersion = 1;

  Map<String, dynamic> toJson() => {
        'v': schemaVersion,
        'i': levelIndex,
        's': seed,
        'e': double.parse(elapsedSec.toStringAsFixed(2)),
        'w': won ? 1 : 0,
        'a': double.parse(accuracy.toStringAsFixed(3)),
        'sc': score,
        't': savedAtMs,
        'ev': [for (final e in events) e.toList()],
      };

  static GhostTape? fromJson(Map<String, dynamic>? map) {
    if (map == null) return null;
    final v = (map['v'] as num?)?.toInt() ?? 0;
    if (v != schemaVersion) return null;
    final events = <TapeEvent>[];
    for (final raw in (map['ev'] as List<dynamic>?) ?? const []) {
      if (raw is List) {
        final e = TapeEvent.fromList(raw);
        if (e != null) events.add(e);
      }
    }
    return GhostTape(
      levelIndex: ((map['i'] as num?)?.toInt() ?? 1).clamp(1, 999),
      seed: ((map['s'] as num?)?.toInt() ?? 1) & 0x7fffffff,
      elapsedSec: ((map['e'] as num?)?.toDouble() ?? 0).clamp(0, 600),
      won: (map['w'] as num?)?.toInt() == 1,
      accuracy: ((map['a'] as num?)?.toDouble() ?? 0).clamp(0, 1),
      score: ((map['sc'] as num?)?.toInt() ?? 0).clamp(0, 999999),
      events: events,
      savedAtMs: ((map['t'] as num?)?.toInt() ?? 0).clamp(0, 4102444800000),
    );
  }

  String encode() {
    final bytes = utf8.encode(jsonEncode(toJson()));
    return base64UrlEncode(bytes);
  }

  static GhostTape? tryDecode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(utf8.decode(base64Url.decode(raw)))
          as Map<String, dynamic>;
      return fromJson(map);
    } catch (_) {
      return null;
    }
  }

  int get encodedByteLength => utf8.encode(jsonEncode(toJson())).length;

  /// Insert/replace [tape] for its level; evict oldest until under total cap.
  static Map<int, String> storeEncoded(
    Map<int, String> current,
    GhostTape tape,
  ) {
    final encoded = tape.encode();
    if (encoded.length > maxEncodedBytes) {
      // Drop late events until it fits.
      var trimmed = tape;
      while (trimmed.events.length > 8 &&
          trimmed.encodedByteLength > maxEncodedBytes) {
        final keep = (trimmed.events.length * 0.85).floor();
        trimmed = GhostTape(
          levelIndex: trimmed.levelIndex,
          seed: trimmed.seed,
          elapsedSec: trimmed.elapsedSec,
          won: trimmed.won,
          accuracy: trimmed.accuracy,
          score: trimmed.score,
          events: trimmed.events.sublist(0, keep),
          savedAtMs: trimmed.savedAtMs,
        );
      }
      if (trimmed.encodedByteLength > maxEncodedBytes) return current;
      return storeEncoded(current, trimmed);
    }

    final next = Map<int, String>.from(current);
    next[tape.levelIndex] = encoded;

    int total() => next.values.fold<int>(0, (a, b) => a + b.length);
    while (total() > maxTotalEncodedBytes && next.isNotEmpty) {
      // Evict oldest by savedAtMs.
      GhostTape? oldest;
      var oldestKey = -1;
      for (final e in next.entries) {
        final g = GhostTape.tryDecode(e.value);
        if (g == null) {
          next.remove(e.key);
          continue;
        }
        if (oldest == null || g.savedAtMs < oldest.savedAtMs) {
          oldest = g;
          oldestKey = e.key;
        }
      }
      if (oldestKey < 0) break;
      next.remove(oldestKey);
    }
    return next;
  }
}

/// Records quantized inputs during a live attempt.
class InputRecorder {
  InputRecorder({required this.seed});

  final int seed;
  final List<TapeEvent> _events = [];
  int? _lastAimA;
  int? _lastAimB;
  bool? _lastFlow;
  bool? _lastLid;

  void aim({required double tSec, required double angleDeg, required double force}) {
    final a = (angleDeg * 2).round().clamp(-40, 160);
    final b = (force * 100).round().clamp(0, 100);
    if (_lastAimA == a && _lastAimB == b) return;
    // Only keep aim samples if angle/force moved enough vs last kept.
    if (_lastAimA != null &&
        (_lastAimA! - a).abs() < 2 &&
        (_lastAimB! - b).abs() < 3) {
      return;
    }
    _lastAimA = a;
    _lastAimB = b;
    _events.add(TapeEvent(tMs: _ms(tSec), kind: TapeEventKind.aim, a: a, b: b));
  }

  void flow({required double tSec, required bool on}) {
    if (_lastFlow == on) return;
    _lastFlow = on;
    _events.add(TapeEvent(tMs: _ms(tSec), kind: TapeEventKind.flow, a: on ? 1 : 0));
  }

  void lid({required double tSec, required bool open}) {
    if (_lastLid == open) return;
    _lastLid = open;
    _events.add(TapeEvent(tMs: _ms(tSec), kind: TapeEventKind.lid, a: open ? 1 : 0));
  }

  void supply({required double tSec, required int kindIndex}) {
    _events.add(
      TapeEvent(
        tMs: _ms(tSec),
        kind: TapeEventKind.supply,
        a: kindIndex.clamp(0, 15),
      ),
    );
  }

  GhostTape finish({
    required int levelIndex,
    required double elapsedSec,
    required bool won,
    required double accuracy,
    required int score,
  }) {
    return GhostTape(
      levelIndex: levelIndex,
      seed: seed,
      elapsedSec: elapsedSec,
      won: won,
      accuracy: accuracy,
      score: score,
      events: List.unmodifiable(_events),
      savedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
  }

  int _ms(double tSec) => (tSec * 1000).round().clamp(0, 600000);
}

/// Replays a [GhostTape] into a headless [PhysicsEngine]-like driver API.
class GhostDriver {
  GhostDriver({
    required this.tape,
    required this.applyAim,
    required this.applyFlow,
    required this.applyLid,
    required this.applySupply,
    required this.step,
  }) : _events = tape.events;

  final GhostTape tape;
  final void Function(double angleDeg, double force) applyAim;
  final void Function(bool on) applyFlow;
  final void Function(bool open) applyLid;
  final void Function(int kindIndex) applySupply;
  final void Function(double dt) step;

  final List<TapeEvent> _events;
  int _i = 0;
  double _t = 0;

  void reset() {
    _i = 0;
    _t = 0;
  }

  void update(double dt) {
    final nextT = _t + dt;
    while (_i < _events.length && _events[_i].tMs / 1000.0 <= nextT + 1e-6) {
      final e = _events[_i++];
      switch (e.kind) {
        case TapeEventKind.aim:
          applyAim(e.angleDeg, e.force);
        case TapeEventKind.flow:
          applyFlow(e.flag);
        case TapeEventKind.lid:
          applyLid(e.flag);
        case TapeEventKind.supply:
          applySupply(e.a);
      }
    }
    step(dt);
    _t = nextT;
  }
}

/// Time Attack medal thresholds (seconds) from the 3★ time gate (18s).
class TimeAttackPar {
  TimeAttackPar._();

  static const double goldSec = 18.0;
  static const double silverSec = 22.5;
  static const double bronzeSec = 28.0;

  /// 0 none, 1 bronze, 2 silver, 3 gold.
  static int medalFor(double elapsedSec) {
    if (elapsedSec <= goldSec) return 3;
    if (elapsedSec <= silverSec) return 2;
    if (elapsedSec <= bronzeSec) return 1;
    return 0;
  }

  static double parForMedal(int medal) => switch (medal) {
        3 => goldSec,
        2 => silverSec,
        1 => bronzeSec,
        _ => double.nan,
      };
}
