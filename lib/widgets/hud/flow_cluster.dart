import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../hud/hud_logic.dart';
import '../../l10n/l10n_ext.dart';
import '../../ui/tokens/splash_tokens.dart';
import 'hud_glass.dart';

/// Bottom-right FLOW gel button with patience ring, pressure slider, micro chips.
class FlowCluster extends StatefulWidget {
  const FlowCluster({
    super.key,
    required this.isFlowing,
    required this.toggleMode,
    required this.onFlowChanged,
    required this.patience,
    this.flowPressure = 1.0,
    this.pressureFlowEnabled = true,
    this.onPressureChanged,
    this.burstMode = false,
    this.burstCharge = 0.0,
    this.isChargingBurst = false,
    this.onBurstRelease,
    this.angleDeg = 32,
    this.force = 0.56,
    this.customLabel,
    this.customColor,
    this.compact = false,
    this.reducedMotion = false,
  });

  final bool isFlowing;
  final bool toggleMode;
  final ValueChanged<bool> onFlowChanged;
  final double patience;
  final double flowPressure;
  final bool pressureFlowEnabled;
  final ValueChanged<double>? onPressureChanged;
  final bool burstMode;
  final double burstCharge;
  final bool isChargingBurst;
  final VoidCallback? onBurstRelease;
  final double angleDeg;
  final double force;
  final String? customLabel;
  final Color? customColor;
  final bool compact;
  final bool reducedMotion;

  @override
  State<FlowCluster> createState() => _FlowClusterState();
}

class _FlowClusterState extends State<FlowCluster> {
  int? _activePointer;
  double? _startY;
  double _startPressure = 1.0;

  void _releasePointer(int pointer) {
    if (_activePointer == pointer) {
      _activePointer = null;
      _startY = null;
      if (widget.burstMode) {
        widget.onBurstRelease?.call();
      } else {
        widget.onFlowChanged(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final active =
        widget.burstMode ? widget.isChargingBurst : widget.isFlowing;
    final latched = widget.toggleMode && widget.isFlowing && !widget.burstMode;
    final patienceWarn = isHudLowResource(widget.patience);
    final dial = widget.compact ? 68.0 : 88.0;
    final bg = widget.customColor ??
        (latched
            ? t.goldDeep
            : active
                ? t.gold
                : t.azure);
    final label = widget.customLabel ??
        (widget.burstMode
            ? (widget.isChargingBurst ? l10n.charging : l10n.charge)
            : (widget.isFlowing ? l10n.flowing : l10n.flow));

    final gel = SizedBox(
      width: dial,
      height: dial,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(dial, dial),
            painter: _PatienceRingPainter(
              patience: widget.patience.clamp(0.0, 1.0),
              color: patienceWarn ? t.coral : t.mint,
              track: t.glassBorder,
              burst: widget.burstMode
                  ? widget.burstCharge.clamp(0.0, 1.0)
                  : null,
              burstColor: t.gold,
            ),
          ),
          AnimatedScale(
            scale: active ? 0.94 : 1.0,
            duration: widget.reducedMotion ? Duration.zero : t.durationFast,
            child: AnimatedContainer(
              duration: widget.reducedMotion ? Duration.zero : t.durationFast,
              width: dial - 18,
              height: dial - 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(bg, Colors.white, 0.28)!,
                    bg,
                    Color.lerp(bg, Colors.black, 0.12)!,
                  ],
                ),
                border: Border.all(
                  color: latched
                      ? t.goldDeep
                      : patienceWarn
                          ? t.coral
                          : Colors.white.withValues(alpha: 0.55),
                  width: latched || patienceWarn ? 2.4 : 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: bg.withValues(alpha: active ? 0.55 : 0.28),
                    blurRadius: active ? 16 : 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    widget.burstMode
                        ? Icons.bolt_rounded
                        : (active
                            ? Icons.water_drop_rounded
                            : Icons.play_arrow_rounded),
                    color: Colors.white,
                    size: 22,
                  ),
                  Text(
                    label,
                    style: t.caption.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    final button = Semantics(
      button: true,
      label: widget.toggleMode
          ? (widget.isFlowing ? l10n.stopStream : l10n.startStream)
          : l10n.holdToStream,
      child: widget.toggleMode
          ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => widget.onFlowChanged(!widget.isFlowing),
              child: gel,
            )
          : Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) {
                if (_activePointer == null) {
                  // Slingshot release latches flow without a hold — tap FLOW to stop.
                  if (widget.isFlowing) {
                    widget.onFlowChanged(false);
                    return;
                  }
                  _activePointer = e.pointer;
                  _startY = e.position.dy;
                  _startPressure = widget.flowPressure;
                  widget.onFlowChanged(true);
                }
              },
              onPointerMove: (e) {
                if (_activePointer == e.pointer &&
                    widget.pressureFlowEnabled &&
                    _startY != null &&
                    widget.onPressureChanged != null) {
                  final dy = _startY! - e.position.dy;
                  widget.onPressureChanged!(
                    (_startPressure + dy / 110.0).clamp(0.45, 1.30),
                  );
                }
              },
              onPointerUp: (e) => _releasePointer(e.pointer),
              onPointerCancel: (e) => _releasePointer(e.pointer),
              child: gel,
            ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            HudIdleFade(
              isFlowing: widget.isFlowing,
              reducedMotion: widget.reducedMotion,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _MicroChip(
                    label: '${widget.angleDeg.toStringAsFixed(0)}°',
                  ),
                  SizedBox(width: t.space1),
                  _MicroChip(
                    label: widget.force.toStringAsFixed(2),
                  ),
                ],
              ),
            ),
            SizedBox(height: t.space2),
            button,
          ],
        ),
        if (widget.pressureFlowEnabled && !widget.burstMode) ...[
          SizedBox(width: t.space2),
          _PressureSlider(
            value: widget.flowPressure,
            onChanged: widget.onPressureChanged,
            enabled: widget.isFlowing || widget.toggleMode,
          ),
        ],
      ],
    );
  }
}

class _MicroChip extends StatelessWidget {
  const _MicroChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: t.space2, vertical: 3),
      decoration: hudGlassDecoration(
        t,
        radius: BorderRadius.circular(t.radiusSm),
      ),
      child: Text(
        label,
        style: t.caption.copyWith(
          fontWeight: FontWeight.w800,
          color: t.ink,
          fontSize: 10,
        ),
      ),
    );
  }
}

class _PressureSlider extends StatelessWidget {
  const _PressureSlider({
    required this.value,
    required this.onChanged,
    required this.enabled,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ratio = ((value - 0.45) / (1.30 - 0.45)).clamp(0.0, 1.0);
    return SizedBox(
      height: 88,
      width: 28,
      child: RotatedBox(
        quarterTurns: -1,
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 6,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            activeTrackColor: t.azure,
            inactiveTrackColor: t.glassBorder,
            thumbColor: enabled ? t.azureDeep : t.inkSoft,
          ),
          child: Slider(
            value: ratio,
            onChanged: enabled && onChanged != null
                ? (v) => onChanged!(0.45 + v * (1.30 - 0.45))
                : null,
          ),
        ),
      ),
    );
  }
}

class _PatienceRingPainter extends CustomPainter {
  _PatienceRingPainter({
    required this.patience,
    required this.color,
    required this.track,
    this.burst,
    this.burstColor,
  });

  final double patience;
  final Color color;
  final Color track;
  final double? burst;
  final Color? burstColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 5.0;
    final rect = Offset.zero & size;
    final trackPaint = Paint()
      ..color = track.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect.deflate(stroke / 2), 0, math.pi * 2, false, trackPaint);
    canvas.drawArc(
      rect.deflate(stroke / 2),
      -math.pi / 2,
      math.pi * 2 * patience,
      false,
      fillPaint,
    );

    if (burst != null && burstColor != null) {
      final burstPaint = Paint()
        ..color = burstColor!.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        rect.deflate(stroke + 3),
        -math.pi / 2,
        math.pi * 2 * burst!,
        false,
        burstPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PatienceRingPainter oldDelegate) =>
      oldDelegate.patience != patience ||
      oldDelegate.burst != burst ||
      oldDelegate.color != color;
}
