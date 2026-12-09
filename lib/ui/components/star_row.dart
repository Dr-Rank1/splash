import 'package:flutter/material.dart';

import '../tokens/splash_tokens.dart';

/// Animated 0–3 star rating row.
class StarRow extends StatelessWidget {
  const StarRow({
    super.key,
    required this.stars,
    this.size = 28,
    this.animated = true,
  });

  final int stars;
  final double size;
  final bool animated;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final filled = stars.clamp(0, 3);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        final on = i < filled;
        final icon = Icon(
          on ? Icons.star_rounded : Icons.star_border_rounded,
          color: on ? t.gold : t.inkSoft,
          size: size,
        );
        if (!animated || reduced) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: t.space1),
            child: icon,
          );
        }
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: t.space1),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.6, end: on ? 1.0 : 0.85),
            duration: t.durationSlow + Duration(milliseconds: i * 80),
            curve: t.easeOutBack,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: icon,
          ),
        );
      }),
    );
  }
}
