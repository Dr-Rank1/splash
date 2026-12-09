import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:liquid_progress_indicator_v2/liquid_progress_indicator.dart';

import '../../hud/hud_logic.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/tokens/splash_tokens.dart';
import 'hud_glass.dart';

/// Bottom meters: circular target fill + slim tank/mess/(noise) bars.
class MetersCluster extends StatelessWidget {
  const MetersCluster({
    super.key,
    required this.bowlFill,
    required this.bladder,
    required this.messRatio,
    required this.targetKind,
    this.secondaryFill,
    this.stealthNoise,
    this.bullseyeGlow = false,
    this.compact = false,
    this.anchorKey,
  });

  final double bowlFill;
  final double bladder;
  final double messRatio;
  final TargetKind targetKind;
  final double? secondaryFill;
  final double? stealthNoise;
  final bool bullseyeGlow;
  final bool compact;
  final Key? anchorKey;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final tankWarn = isHudLowResource(bladder);
    final messWarn = isHudHighMess(messRatio);
    final gaugeSize = compact ? 48.0 : 68.0;

    return Container(
      key: anchorKey,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? t.space2 : t.space3,
        vertical: compact ? t.space1 : t.space2,
      ),
      decoration: hudGlassDecoration(
        t,
        warning: tankWarn || messWarn,
        radius: BorderRadius.circular(t.radiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TargetGauge(
            fill: bowlFill,
            secondary: secondaryFill,
            size: gaugeSize,
            glow: bullseyeGlow,
            label: l10n.gaugeLabel(targetKind),
          ),
          SizedBox(width: t.space3),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _IconBar(
                icon: Icons.local_drink_rounded,
                label: l10n.hudTank,
                value: bladder,
                color: tankWarn ? t.coral : t.gold,
                warning: tankWarn,
              ),
              SizedBox(height: t.space2),
              _IconBar(
                icon: Icons.water_damage_rounded,
                label: l10n.hudMess,
                value: messRatio,
                color: messWarn ? t.coral : t.goldDeep,
                warning: messWarn,
              ),
              if (stealthNoise != null) ...[
                SizedBox(height: t.space2),
                _IconBar(
                  icon: Icons.hearing_rounded,
                  label: l10n.hudNoise,
                  value: stealthNoise!,
                  color: stealthNoise! > 0.6 ? t.coral : t.violet,
                  warning: stealthNoise! > 0.6,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _TargetGauge extends StatelessWidget {
  const _TargetGauge({
    required this.fill,
    required this.size,
    required this.label,
    this.secondary,
    this.glow = false,
  });

  final double fill;
  final double? secondary;
  final double size;
  final String label;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (secondary != null)
                CustomPaint(
                  size: Size(size, size),
                  painter: _HalfRingPainter(
                    progress: secondary!.clamp(0.0, 1.0),
                    color: t.mint,
                    stroke: 4,
                  ),
                ),
              Container(
                decoration: glow
                    ? BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: t.gold.withValues(alpha: 0.55),
                            blurRadius: 12,
                            spreadRadius: 1,
                          ),
                        ],
                      )
                    : null,
                child: LiquidCircularProgressIndicator(
                  value: fill.clamp(0.04, 1.0),
                  backgroundColor: t.surface.withValues(alpha: 0.55),
                  valueColor: AlwaysStoppedAnimation(t.azure),
                  borderWidth: 1.5,
                  borderColor: t.glassBorder,
                  center: Text(
                    '${(fill * 100).round()}%',
                    style: t.caption.copyWith(
                      color: t.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: size * 0.18,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 2),
        Text(
          label,
          style: t.caption.copyWith(
            color: t.inkSoft,
            fontWeight: FontWeight.w800,
            fontSize: 9,
          ),
        ),
      ],
    );
  }
}

class _HalfRingPainter extends CustomPainter {
  _HalfRingPainter({
    required this.progress,
    required this.color,
    required this.stroke,
  });

  final double progress;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final rect = Offset.zero & size;
    canvas.drawArc(
      rect.deflate(stroke),
      -math.pi / 2,
      math.pi * progress.clamp(0.0, 1.0),
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _HalfRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _IconBar extends StatefulWidget {
  const _IconBar({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.warning,
  });

  final IconData icon;
  final String label;
  final double value;
  final Color color;
  final bool warning;

  @override
  State<_IconBar> createState() => _IconBarState();
}

class _IconBarState extends State<_IconBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    if (widget.warning) _pulse.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _IconBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.warning && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.warning && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final p = widget.value.clamp(0.0, 1.0);

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final scale = widget.warning && !reduced
            ? 1.0 + _pulse.value * 0.06
            : 1.0;
        return Transform.scale(
          scale: scale,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 13, color: widget.color),
              SizedBox(width: 4),
              SizedBox(
                width: 54,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.label} ${(p * 100).round()}%',
                      style: t.caption.copyWith(
                        color: widget.color,
                        fontWeight: FontWeight.w800,
                        fontSize: 9.5,
                      ),
                    ),
                    SizedBox(height: 2),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: p <= 0 ? 0.01 : p,
                        minHeight: 5,
                        backgroundColor: t.surface.withValues(alpha: 0.5),
                        color: widget.color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
