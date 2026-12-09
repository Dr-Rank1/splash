import 'package:flutter/material.dart';

import '../../config/economy_config.dart';
import '../../data/levels.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/components/fancy_progress_bar.dart';
import '../../ui/tokens/splash_tokens.dart';

/// Chapter title, star progress, and claimable chest milestones.
class ChapterHeader extends StatelessWidget {
  const ChapterHeader({
    super.key,
    required this.chapterIndex,
    required this.progress,
    required this.onClaimChest,
  });

  final int chapterIndex;
  final PlayerProgress progress;
  final void Function(int threshold) onClaimChest;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final levels = LevelCatalog.levelsForChapter(chapterIndex);
    final earned = levels.fold<int>(
      0,
      (sum, lvl) => sum + (progress.starsByLevel[lvl.index] ?? 0),
    );
    final total = LevelCatalog.maxStarsForChapter(chapterIndex);
    final mid = EconomyConfig.chapterChestMidStars;
    final full = EconomyConfig.chapterChestFullStars;
    final midKey = EconomyConfig.chestKey(chapterIndex, mid);
    final fullKey = EconomyConfig.chestKey(chapterIndex, full);
    final midClaimed = progress.claimedChapterChests.contains(midKey);
    final fullClaimed = progress.claimedChapterChests.contains(fullKey);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: t.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.chapterTitle(chapterIndex),
            style: t.h2.copyWith(color: t.ink),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: t.space2),
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 420;
              final progressCol = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.chapterStarsProgress(earned, total),
                    style: t.caption.copyWith(color: t.inkSoft),
                  ),
                  SizedBox(height: t.space1),
                  FancyProgressBar(
                    value: total == 0 ? 0 : earned / total,
                    height: 10,
                  ),
                ],
              );
              final chests = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ChestChip(
                    label: l10n.chapterChestMid(mid),
                    ready: earned >= mid && !midClaimed,
                    claimed: midClaimed,
                    compact: narrow,
                    onClaim: () => onClaimChest(mid),
                  ),
                  SizedBox(width: t.space2),
                  _ChestChip(
                    label: l10n.chapterChestFull(full),
                    ready: earned >= full && !fullClaimed,
                    claimed: fullClaimed,
                    compact: narrow,
                    onClaim: () => onClaimChest(full),
                  ),
                ],
              );
              if (narrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    progressCol,
                    SizedBox(height: t.space2),
                    chests,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: progressCol),
                  SizedBox(width: t.space3),
                  chests,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ChestChip extends StatelessWidget {
  const _ChestChip({
    required this.label,
    required this.ready,
    required this.claimed,
    required this.onClaim,
    this.compact = false,
  });

  final String label;
  final bool ready;
  final bool claimed;
  final VoidCallback onClaim;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Column(
      children: [
        Icon(
          claimed ? Icons.inventory_2_rounded : Icons.card_giftcard_rounded,
          size: compact ? 20 : 24,
          color: claimed
              ? t.mint
              : ready
                  ? t.goldDeep
                  : t.inkSoft,
        ),
        Text(
          label,
          style: t.caption.copyWith(fontSize: 10, color: t.inkSoft),
        ),
        if (ready)
          TextButton(
            onPressed: onClaim,
            child: Text(l10n.claimChest, style: t.caption),
          )
        else if (claimed)
          Text(l10n.chestClaimed, style: t.caption.copyWith(color: t.mint)),
      ],
    );
  }
}
