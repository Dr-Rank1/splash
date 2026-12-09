import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../models/game_models.dart';

/// Visual / FX feature gates checked by painters and GameScreen.
enum Fx {
  weather,
  streamShader,
  ghostArc,
  /// Live race-ghost stream + outline (Medium+). Distinct from violet best-shot arc.
  raceGhost,
  fog,
  highBurstCaps,
  /// Parallax drift, ambient critters, light rays, vignette (Medium+).
  sceneAtmosphere,
  /// Contact shadows under character / target / props (Medium+).
  contactShadows,
  /// Character squash, richer pets / outfits (Medium+).
  characterPolish,
  /// Liquid sine fill, almost-full glow, lid hinge polish (Medium+).
  targetPolish,
  /// Foam ripples, splat variation, bullseye gold burst (Medium+).
  impactPolish,
}

/// Samples frame timings and resolves an effective quality tier.
class QualityService {
  QualityService({this.preference = GraphicsQuality.auto});

  GraphicsQuality preference;
  GraphicsQuality _autoResolved = GraphicsQuality.medium;
  bool _sampling = false;
  final List<int> _buildMicros = <int>[];
  TimingsCallback? _timingsCallback;

  /// Effective tier after Auto resolution (or the manual preference).
  GraphicsQuality get effective {
    if (preference == GraphicsQuality.auto) return _autoResolved;
    return preference;
  }

  /// Whether a given FX feature is allowed at the effective tier.
  bool allows(Fx fx) {
    final q = effective;
    switch (fx) {
      case Fx.weather:
        return q == GraphicsQuality.high || q == GraphicsQuality.medium;
      case Fx.streamShader:
        return q != GraphicsQuality.low;
      case Fx.ghostArc:
        return q == GraphicsQuality.high;
      case Fx.raceGhost:
        return q == GraphicsQuality.high || q == GraphicsQuality.medium;
      case Fx.fog:
        return q != GraphicsQuality.low;
      case Fx.highBurstCaps:
        return q == GraphicsQuality.high;
      case Fx.sceneAtmosphere:
      case Fx.contactShadows:
      case Fx.characterPolish:
      case Fx.targetPolish:
      case Fx.impactPolish:
        return q != GraphicsQuality.low;
    }
  }

  /// Shader stream segment budget (medium uses fewer segments).
  int streamShaderSegments() {
    switch (effective) {
      case GraphicsQuality.low:
        return 0;
      case GraphicsQuality.medium:
      case GraphicsQuality.auto:
        return 14;
      case GraphicsQuality.high:
        return 28;
    }
  }

  /// Burst / ripple / decal list caps scaled by quality.
  int burstCap() => allows(Fx.highBurstCaps) ? 90 : 36;
  int rippleCap() => allows(Fx.highBurstCaps) ? 10 : 4;
  int decalCap() => allows(Fx.highBurstCaps) ? 48 : 18;

  /// Begin ~3s frame-timing sample at the start of a round (Auto only).
  void beginRoundSample() {
    if (preference != GraphicsQuality.auto) return;
    _stopListening();
    _buildMicros.clear();
    _sampling = true;
    _timingsCallback = _onTimings;
    SchedulerBinding.instance.addTimingsCallback(_timingsCallback!);
  }

  void endRoundSample() => _stopListening();

  void dispose() => _stopListening();

  void _stopListening() {
    final cb = _timingsCallback;
    if (cb != null) {
      SchedulerBinding.instance.removeTimingsCallback(cb);
      _timingsCallback = null;
    }
    _sampling = false;
  }

  void _onTimings(List<FrameTiming> timings) {
    if (!_sampling) return;
    for (final t in timings) {
      _buildMicros.add(t.totalSpan.inMicroseconds);
    }
    // ~3s at 60fps ≈ 180 frames; sample enough then decide.
    if (_buildMicros.length >= 90) {
      _resolveAuto();
      _stopListening();
    }
  }

  void _resolveAuto() {
    if (_buildMicros.isEmpty) return;
    final sorted = List<int>.from(_buildMicros)..sort();
    final p90 = sorted[(sorted.length * 0.9).floor().clamp(0, sorted.length - 1)];
    // ~16ms budget; stay above for a while before downgrade.
    if (p90 > 18000) {
      _autoResolved = GraphicsQuality.low;
    } else if (p90 > 16500) {
      _autoResolved = GraphicsQuality.medium;
    } else if (_autoResolved == GraphicsQuality.low && p90 < 14000) {
      // Upgrade rarely / only when clearly under budget.
      _autoResolved = GraphicsQuality.medium;
    } else if (_autoResolved == GraphicsQuality.medium && p90 < 12000) {
      _autoResolved = GraphicsQuality.high;
    }
    if (kDebugMode) {
      debugPrint(
        'QualityService auto → ${_autoResolved.id} (p90=${p90 / 1000.0}ms)',
      );
    }
  }
}
