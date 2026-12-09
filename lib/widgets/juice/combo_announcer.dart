import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_theme.dart';

/// Big localized combo banner ("ON FIRE!" etc.) — cheap opacity fade only.
class ComboAnnouncerBanner extends StatelessWidget {
  const ComboAnnouncerBanner({
    super.key,
    required this.label,
    required this.progress,
    this.reducedMotion = false,
  });

  final String label;
  final double progress;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty || progress <= 0) return const SizedBox.shrink();
    final t = progress.clamp(0.0, 1.0);
    final opacity = reducedMotion
        ? t
        : (t < 0.15 ? t / 0.15 : (t > 0.75 ? (1.0 - t) / 0.25 : 1.0))
            .clamp(0.0, 1.0);
    final scale = reducedMotion ? 1.0 : (0.92 + 0.08 * opacity);

    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: Transform.scale(
          scale: scale,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: AppColors.gold,
              shadows: [
                Shadow(
                  color: AppColors.ink.withValues(alpha: 0.55),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
                Shadow(
                  color: AppColors.coral.withValues(alpha: 0.45),
                  blurRadius: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft screen-edge glow for combo escalation (no saveLayer).
class ComboEdgeGlow extends StatelessWidget {
  const ComboEdgeGlow({
    super.key,
    required this.intensity,
  });

  final double intensity;

  @override
  Widget build(BuildContext context) {
    if (intensity <= 0.02) return const SizedBox.shrink();
    final a = (0.12 + intensity * 0.28).clamp(0.0, 0.4);
    return IgnorePointer(
      child: CustomPaint(
        painter: _EdgeGlowPainter(alpha: a),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _EdgeGlowPainter extends CustomPainter {
  _EdgeGlowPainter({required this.alpha});

  final double alpha;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFFFB020).withValues(alpha: alpha),
          Colors.transparent,
          Colors.transparent,
          const Color(0xFFFF6B4A).withValues(alpha: alpha * 0.85),
        ],
        stops: const [0.0, 0.18, 0.82, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, paint);

    final side = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFFFFB020).withValues(alpha: alpha * 0.7),
          Colors.transparent,
          Colors.transparent,
          const Color(0xFFFFB020).withValues(alpha: alpha * 0.7),
        ],
        stops: const [0.0, 0.12, 0.88, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, side);
  }

  @override
  bool shouldRepaint(covariant _EdgeGlowPainter oldDelegate) =>
      oldDelegate.alpha != alpha;
}

/// Brief white flash on win (opacity only).
class WinScreenFlash extends StatelessWidget {
  const WinScreenFlash({super.key, required this.intensity});

  final double intensity;

  @override
  Widget build(BuildContext context) {
    if (intensity <= 0.02) return const SizedBox.shrink();
    return IgnorePointer(
      child: ColoredBox(
        color: Colors.white.withValues(alpha: intensity.clamp(0.0, 0.55)),
        child: const SizedBox.expand(),
      ),
    );
  }
}
