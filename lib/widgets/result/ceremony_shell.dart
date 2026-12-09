import 'package:flutter/material.dart';

import '../../ui/ui.dart';

/// Gradient glass panel with soft reward glow used by result overlays.
class CeremonyShell extends StatelessWidget {
  const CeremonyShell({
    super.key,
    required this.child,
    this.glowColor,
  });

  final Widget child;
  final Color? glowColor;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final glow = glowColor ?? t.gold;

    return Container(
      margin: EdgeInsets.all(t.space3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(t.radiusLg),
        boxShadow: [
          BoxShadow(
            color: glow.withValues(alpha: 0.35),
            blurRadius: 28,
            spreadRadius: 2,
          ),
          ...t.shadowColored(t.azureDeep),
        ],
      ),
      child: Container(
        padding: EdgeInsets.all(t.space4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(t.radiusLg),
          border: Border.all(color: t.glassBorder, width: 1.5),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              t.surface,
              Color.lerp(t.surface, t.azure, 0.08)!,
              Color.lerp(t.surface, t.aqua, 0.12)!,
            ],
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Empty slot reserved for a future XP progress bar.
class ResultXpBarSlot extends StatelessWidget {
  const ResultXpBarSlot({super.key, this.child});

  /// When a later prompt fills XP, pass the bar here.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: const ValueKey('result_xp_bar_slot'),
      child: child ?? const SizedBox.shrink(),
    );
  }
}
