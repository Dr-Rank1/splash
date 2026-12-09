import 'package:flutter/material.dart';

import '../../ui/tokens/splash_tokens.dart';

/// Semi-opaque gradient glass fill (no BackdropFilter — safe over the playfield).
BoxDecoration hudGlassDecoration(
  SplashTokens t, {
  bool warning = false,
  bool emphasize = false,
  BorderRadius? radius,
}) {
  final base = t.glass;
  final edge = warning
      ? t.coral
      : emphasize
          ? t.azure
          : t.glassBorder;
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.lerp(base, Colors.white, 0.18)!.withValues(alpha: 0.88),
        base.withValues(alpha: 0.78),
      ],
    ),
    borderRadius: radius ?? BorderRadius.circular(t.radiusPill),
    border: Border.all(
      color: edge.withValues(alpha: warning || emphasize ? 0.95 : 0.75),
      width: warning || emphasize ? 1.6 : 1.0,
    ),
    boxShadow: [
      BoxShadow(
        color: (warning ? t.coral : t.azureDeep).withValues(alpha: 0.12),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );
}

/// Fades non-critical chrome while the player is flowing.
class HudIdleFade extends StatelessWidget {
  const HudIdleFade({
    super.key,
    required this.isFlowing,
    required this.child,
    this.reducedMotion = false,
  });

  final bool isFlowing;
  final Widget child;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AnimatedOpacity(
      opacity: isFlowing ? 0.45 : 1.0,
      duration: reducedMotion ? Duration.zero : t.durationNormal,
      child: child,
    );
  }
}
