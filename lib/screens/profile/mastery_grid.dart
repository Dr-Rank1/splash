import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/ui.dart';

/// Target mastery rings (Rookie → Gold) with hits-to-next.
class MasteryGrid extends StatelessWidget {
  const MasteryGrid({super.key, required this.progress});

  final PlayerProgress progress;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final kinds = TargetKind.values
        .where((k) => (progress.hitsByTarget[k.name] ?? 0) > 0)
        .toList();
    if (kinds.isEmpty) {
      return Text(
        l10n.targetMastery,
        style: t.caption.copyWith(color: t.inkSoft),
      );
    }

    return Wrap(
      spacing: t.space2,
      runSpacing: t.space2,
      children: [
        for (final kind in kinds.take(8))
          SizedBox(
            width: 92,
            child: Column(
              children: [
                SizedBox(
                  width: 52,
                  height: 52,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: progress.masteryProgress(kind),
                        strokeWidth: 5,
                        backgroundColor: t.glassBorder,
                        color: t.azure,
                      ),
                      Text(
                        l10n.masteryRank(progress.masteryRankFor(kind)),
                        style: t.caption.copyWith(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          color: t.ink,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: t.space1),
                Text(
                  l10n.gaugeLabel(kind),
                  style: t.caption.copyWith(fontWeight: FontWeight.w800),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
                Text(
                  progress.hitsToNextMastery(kind) == 0
                      ? l10n.profileMasteryMax
                      : l10n.profileHitsToNext(
                          progress.hitsToNextMastery(kind),
                        ),
                  style: t.caption.copyWith(color: t.inkSoft, fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
