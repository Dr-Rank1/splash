import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../l10n/l10n_ext.dart';
import '../../ui/ui.dart';

/// One-by-one star pop with optional shimmer sparkle.
class CeremonyStarBurst extends StatelessWidget {
  const CeremonyStarBurst({
    super.key,
    required this.shown,
    required this.earned,
    required this.reducedMotion,
  });

  final int shown;
  final int earned;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      label: '$shown of 3 stars',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (i) {
          final on = i < shown && i < earned;
          Widget star = Icon(
            on ? Icons.star_rounded : Icons.star_outline_rounded,
            size: 40,
            color: on ? t.gold : t.line,
          );
          if (on && !reducedMotion) {
            star = star
                .animate()
                .scale(
                  begin: const Offset(0.2, 0.2),
                  end: const Offset(1, 1),
                  duration: 280.ms,
                  curve: Curves.easeOutBack,
                )
                .then()
                .shimmer(duration: 400.ms, color: Colors.white70);
          }
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: t.space2),
            child: star,
          );
        }),
      ),
    );
  }
}

/// Brief coin icons rising toward the currency pill.
class CoinShower extends StatelessWidget {
  const CoinShower({super.key, required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    if (!active) return const SizedBox.shrink();
    final t = context.tokens;
    return SizedBox(
      height: 28,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          5,
          (i) => Icon(Icons.monetization_on_rounded, color: t.gold, size: 18)
              .animate(delay: (i * 40).ms)
              .slideY(begin: 0.8, end: -0.6, duration: 500.ms)
              .fadeOut(delay: 300.ms),
        ),
      ),
    );
  }
}

/// Swipe-to-mop spill bonus strip.
class MopBonusStrip extends StatelessWidget {
  const MopBonusStrip({
    super.key,
    required this.progress,
    required this.onDrag,
  });

  final double progress;
  final ValueChanged<double> onDrag;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return GestureDetector(
      onHorizontalDragUpdate: (d) => onDrag(d.delta.dx),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: t.space3,
          vertical: t.space2,
        ),
        decoration: BoxDecoration(
          color: t.glass,
          borderRadius: BorderRadius.circular(t.radiusMd),
          border: Border.all(color: t.azure),
        ),
        child: Column(
          children: [
            Text(
              l10n.mopHint((progress * 100).round()),
              style: t.caption.copyWith(color: t.azureDeep),
            ),
            SizedBox(height: t.space1),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: t.surface,
              color: t.mint,
            ),
          ],
        ),
      ),
    );
  }
}
