import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../l10n/l10n_ext.dart';
import '../../meta/level_up_rewards.dart';
import '../../ui/ui.dart';

/// Brief celebration when the player levels up.
Future<void> showLevelUpCelebration(
  BuildContext context, {
  required List<int> levels,
  required bool reducedMotion,
}) async {
  if (levels.isEmpty || !context.mounted) return;
  await showSplashDialog<void>(
    context: context,
    builder: (ctx) => SplashDialog(
      title: ctx.l10n.metaLevelUpTitle,
      child: LevelUpDialog(
        levels: levels,
        reducedMotion: reducedMotion,
      ),
    ),
  );
}

class LevelUpDialog extends StatelessWidget {
  const LevelUpDialog({
    super.key,
    required this.levels,
    required this.reducedMotion,
  });

  final List<int> levels;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final top = levels.last;
    final reward = LevelUpRewards.forLevel(top);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.metaLevelReached(top),
          style: t.display.copyWith(fontSize: 42, color: t.azureDeep),
        )
            .animate()
            .fadeIn(duration: reducedMotion ? 0.ms : 240.ms)
            .scale(
              begin: const Offset(0.9, 0.9),
              end: const Offset(1, 1),
              duration: reducedMotion ? 0.ms : 320.ms,
            ),
        SizedBox(height: t.space3),
        Wrap(
          spacing: t.space2,
          runSpacing: t.space1,
          alignment: WrapAlignment.center,
          children: [
            SplashBadge(
              label: l10n.metaRewardCoins(reward.coins),
              kind: SplashBadgeKind.rare,
              icon: Icons.monetization_on_rounded,
            ),
            if (reward.supply != null)
              SplashBadge(
                label: l10n.metaRewardSupply,
                icon: Icons.inventory_2_rounded,
              ),
            if (reward.hat != null ||
                reward.stream != null ||
                reward.pet != null)
              SplashBadge(
                label: l10n.metaRewardCosmetic,
                kind: SplashBadgeKind.rare,
                icon: Icons.auto_awesome_rounded,
              ),
          ],
        ),
        SizedBox(height: t.space4),
        SplashButton(
          expanded: true,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.metaNice),
        ),
      ],
    );
  }
}
