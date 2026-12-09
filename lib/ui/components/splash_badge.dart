import 'package:flutter/material.dart';

import '../tokens/splash_tokens.dart';

enum SplashBadgeKind { neu, locked, rare, epic, legendary }

/// Pill badge / chip for NEW, LOCKED, rarity, etc.
class SplashBadge extends StatelessWidget {
  const SplashBadge({
    super.key,
    required this.label,
    this.kind = SplashBadgeKind.neu,
    this.icon,
  });

  final String label;
  final SplashBadgeKind kind;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (Color bg, Color fg) = switch (kind) {
      SplashBadgeKind.neu => (
          t.azure.withValues(alpha: 0.16),
          t.azureDeep,
        ),
      SplashBadgeKind.locked => (t.line, t.inkSoft),
      SplashBadgeKind.rare => (
          t.mint.withValues(alpha: 0.18),
          t.mint,
        ),
      SplashBadgeKind.epic => (
          t.violet.withValues(alpha: 0.18),
          t.violet,
        ),
      SplashBadgeKind.legendary => (
          t.gold.withValues(alpha: 0.22),
          t.goldDeep,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: t.space2 + 2,
        vertical: t.space1 + 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(t.radiusPill),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            SizedBox(width: t.space1),
          ],
          Text(
            label,
            style: t.caption.copyWith(
              color: fg,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
