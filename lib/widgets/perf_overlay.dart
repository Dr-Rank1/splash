import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/app_theme.dart';

/// Session-scoped gate for showing the FPS overlay outside [kDebugMode].
class PerfDebugGate {
  static bool enabled = false;
}

/// Debug FPS / frame-time / particle overlay (kDebugMode or secret taps).
class PerfOverlay extends StatefulWidget {
  const PerfOverlay({
    super.key,
    required this.particleCountListenable,
  });

  final ValueListenable<int> particleCountListenable;

  @override
  State<PerfOverlay> createState() => _PerfOverlayState();
}

class _PerfOverlayState extends State<PerfOverlay> {
  double _fps = 0;
  double _buildMs = 0;
  double _rasterMs = 0;
  int _frames = 0;
  Duration _windowStart = Duration.zero;
  TimingsCallback? _cb;

  @override
  void initState() {
    super.initState();
    _cb = _onTimings;
    SchedulerBinding.instance.addTimingsCallback(_cb!);
  }

  @override
  void dispose() {
    if (_cb != null) {
      SchedulerBinding.instance.removeTimingsCallback(_cb!);
    }
    super.dispose();
  }

  void _onTimings(List<FrameTiming> timings) {
    if (!mounted || timings.isEmpty) return;
    var build = 0.0;
    var raster = 0.0;
    for (final t in timings) {
      build += t.buildDuration.inMicroseconds / 1000.0;
      raster += t.rasterDuration.inMicroseconds / 1000.0;
      _frames++;
    }
    build /= timings.length;
    raster /= timings.length;
    final now = SchedulerBinding.instance.currentFrameTimeStamp;
    if (_windowStart == Duration.zero) _windowStart = now;
    final elapsed = (now - _windowStart).inMilliseconds;
    if (elapsed >= 500) {
      final fps = _frames * 1000.0 / elapsed;
      _frames = 0;
      _windowStart = now;
      setState(() {
        _fps = fps;
        _buildMs = build;
        _rasterMs = raster;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: Alignment.bottomLeft,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: ValueListenableBuilder<int>(
              valueListenable: widget.particleCountListenable,
              builder: (context, particles, _) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.ink.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'FPS ${_fps.toStringAsFixed(0)}  '
                    'build ${_buildMs.toStringAsFixed(1)}ms  '
                    'raster ${_rasterMs.toStringAsFixed(1)}ms  '
                    'p=$particles',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
