import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../l10n/l10n_ext.dart';
import '../../meta/xp_curve.dart';
import '../../ui/ui.dart';

/// Animated XP fill shown in the win ceremony slot.
class ResultXpBar extends StatelessWidget {
  const ResultXpBar({
    super.key,
    required this.xpBefore,
    required this.xpGained,
    required this.reducedMotion,
  });

  final int xpBefore;
  final int xpGained;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    if (xpGained <= 0) return const SizedBox.shrink();

    final after = xpBefore + xpGained;
    final level = XpCurve.levelFromXp(after);
    final frac = XpCurve.progressInLevel(after);
    final beforeFrac = XpCurve.progressInLevel(xpBefore);

    return Padding(
      padding: EdgeInsets.only(top: t.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                l10n.metaLevelLabel(level),
                style: t.label.copyWith(color: t.ink),
              ),
              const Spacer(),
              Text(
                l10n.metaXpGain(xpGained),
                style: t.caption.copyWith(
                  color: t.azureDeep,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          SizedBox(height: t.space1),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: beforeFrac, end: frac),
            duration: Duration(milliseconds: reducedMotion ? 0 : 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => FancyProgressBar(value: value),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: reducedMotion ? 0.ms : 280.ms)
        .slideY(begin: 0.12, end: 0);
  }
}
