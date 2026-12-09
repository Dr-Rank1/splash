import 'package:flutter/material.dart';

import '../../meta/xp_curve.dart';
import '../../ui/tokens/splash_tokens.dart';

/// Circular level indicator with XP fill.
class LevelRing extends StatelessWidget {
  const LevelRing({
    super.key,
    required this.playerXp,
    this.size = 36,
    this.strokeWidth = 3.5,
    this.showLabel = true,
  });

  final int playerXp;
  final double size;
  final double strokeWidth;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final level = XpCurve.levelFromXp(playerXp);
    final frac = XpCurve.progressInLevel(playerXp);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: frac,
            strokeWidth: strokeWidth,
            backgroundColor: t.glassBorder,
            color: t.azure,
          ),
          if (showLabel)
            Text(
              '$level',
              style: t.caption.copyWith(
                color: t.ink,
                fontWeight: FontWeight.w900,
                fontSize: size * 0.32,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
        ],
      ),
    );
  }
}
