import 'package:flutter/material.dart';

import '../../data/levels.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/ui.dart';

/// Achievements gallery with locked silhouettes and measurable progress.
class AchievementsGallery extends StatelessWidget {
  const AchievementsGallery({super.key, required this.progress});

  final PlayerProgress progress;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.profileAchievements, style: t.label),
        SizedBox(height: t.space2),
        Wrap(
          spacing: t.space2,
          runSpacing: t.space2,
          children: [
            for (final id in AchievementId.values)
              _AchievementTile(
                id: id,
                earned: progress.earnedAchievements.contains(id),
                progress: _measurable(id),
              ),
          ],
        ),
      ],
    );
  }

  (int current, int goal)? _measurable(AchievementId id) {
    switch (id) {
      case AchievementId.campaignChampion:
        return (progress.totalStars, LevelCatalog.maxStars);
      case AchievementId.blitzRunner:
        return (progress.blitzBestCount.clamp(0, 4), 4);
      case AchievementId.dailyVictor:
        return (progress.dailyCompletedDate == null ? 0 : 1, 1);
      case AchievementId.comboMaster:
        return null;
      case AchievementId.sniper:
      case AchievementId.billiardPro:
      case AchievementId.gentleman:
      case AchievementId.stealthGhost:
        return null;
    }
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({
    required this.id,
    required this.earned,
    required this.progress,
  });

  final AchievementId id;
  final bool earned;
  final (int current, int goal)? progress;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final frac = progress == null || progress!.$2 == 0
        ? (earned ? 1.0 : 0.0)
        : (progress!.$1 / progress!.$2).clamp(0.0, 1.0);

    return SizedBox(
      width: 148,
      child: GlassCard(
        padding: EdgeInsets.all(t.space2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  earned ? Icons.emoji_events_rounded : Icons.lock_outline,
                  size: 18,
                  color: earned ? t.gold : t.inkSoft,
                ),
                SizedBox(width: t.space1),
                Expanded(
                  child: Text(
                    earned ? l10n.achievementTitle(id) : l10n.achievementLocked,
                    style: t.caption.copyWith(
                      fontWeight: FontWeight.w800,
                      color: earned ? t.ink : t.inkSoft,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: t.space1),
            Text(
              '+${id.rewardCoins}',
              style: t.caption.copyWith(color: t.gold, fontSize: 10),
            ),
            if (progress != null) ...[
              SizedBox(height: t.space1),
              FancyProgressBar(value: frac),
              Text(
                l10n.achievementProgress(progress!.$1, progress!.$2),
                style: t.caption.copyWith(fontSize: 10, color: t.inkSoft),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
