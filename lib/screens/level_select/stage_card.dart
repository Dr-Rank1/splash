import 'package:flutter/material.dart';

import '../../config/economy_config.dart';
import '../../l10n/l10n_ext.dart';
import '../../meta/side_quests.dart';
import '../../models/game_models.dart';
import '../../ui/components/glass_card.dart';
import '../../ui/components/splash_badge.dart';
import '../../ui/components/splash_button.dart';
import '../../ui/tokens/splash_tokens.dart';
import 'cached_scene_backdrop.dart';

/// Detail card for a selected stage (panel or sheet content).
class StageCard extends StatefulWidget {
  const StageCard({
    super.key,
    required this.level,
    required this.progress,
    required this.onPlay,
    required this.onOpenHeat,
  });

  final LevelConfig level;
  final PlayerProgress progress;
  final void Function({required bool raceGhost, required bool timeAttack})
      onPlay;
  final VoidCallback onOpenHeat;

  @override
  State<StageCard> createState() => _StageCardState();
}

class _StageCardState extends State<StageCard> {
  bool _raceGhost = false;
  bool _timeAttack = false;

  // Temporary English until l10n keys: raceMyGhost, timeAttackToggle,
  // bestTimeLabel, timeAttackMedal.
  static String _medalLabel(int medal) => switch (medal) {
        3 => 'Gold',
        2 => 'Silver',
        1 => 'Bronze',
        _ => 'Bronze',
      };

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final short = MediaQuery.sizeOf(context).height < 440;
    final level = widget.level;
    final progress = widget.progress;
    final stars = progress.starsByLevel[level.index] ?? 0;
    final bestAcc = progress.bestAccuracyByLevel[level.index];
    final hasGhost = (progress.bestArcByLevel[level.index]?.isNotEmpty ?? false);
    final ghostTape = progress.ghostTapesByLevel[level.index];
    final canRaceGhost = ghostTape != null && ghostTape.isNotEmpty;
    final bestTime = progress.bestTimeByLevel[level.index];
    final medal = progress.timeAttackMedalByLevel[level.index];
    final heatCount = progress.activeModifiers.length;
    final heatBonus = heatCount * EconomyConfig.heatCoinBonusPercent;

    return GlassCard(
      opaque: true,
      padding: EdgeInsets.all(short ? t.space2 : t.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: short ? 48 : 72,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(t.radiusSm),
                      child: CachedSceneBackdrop(
                        scene: level.scene,
                        gradient: LinearGradient(
                          colors: [
                            t.azure.withValues(alpha: 0.15),
                            t.aqua.withValues(alpha: 0.05),
                          ],
                        ),
                        reducedMotion: progress.reducedMotion,
                      ),
                    ),
                  ),
                  SizedBox(height: t.space2),
                  Text(
                    l10n.levelTitle(level.index),
                    style: t.title.copyWith(color: t.ink),
                  ),
                  Text(
                    l10n.levelSubtitle(level.index),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.caption.copyWith(color: t.inkSoft),
                  ),
                  SizedBox(height: t.space2),
                  Text(
                    '${l10n.stageCardHintLabel}: ${l10n.levelHint(level.index)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.caption.copyWith(color: t.ink),
                  ),
                  SizedBox(height: t.space2),
                  Text(
                    l10n.targetMasteryLabel(
                      l10n.gaugeLabel(level.targetKind),
                      l10n.masteryRank(
                        progress.masteryRankFor(level.targetKind),
                      ),
                    ),
                    style: t.label.copyWith(color: t.azureDeep),
                  ),
                  SizedBox(height: t.space2),
                  _StarReqRow(label: l10n.starReq1, met: stars >= 1),
                  _StarReqRow(label: l10n.starReq2, met: stars >= 2),
                  _StarReqRow(label: l10n.starReq3, met: stars >= 3),
                  SizedBox(height: t.space2),
                  Wrap(
                    spacing: t.space1,
                    runSpacing: t.space1,
                    children: [
                      for (final q in SideQuestGenerator.forLevel(level))
                        SplashBadge(
                          label: l10n.metaSideQuestLabel(q.kind.name),
                          kind: progress.sideQuestMedals.contains(q.id)
                              ? SplashBadgeKind.rare
                              : SplashBadgeKind.locked,
                          icon: progress.sideQuestMedals.contains(q.id)
                              ? Icons.military_tech_rounded
                              : Icons.military_tech_outlined,
                        ),
                    ],
                  ),
                  if (bestAcc != null)
                    Text(
                      l10n.bestAccuracyLabel((bestAcc * 100).round()),
                      style: t.caption.copyWith(color: t.inkSoft),
                    ),
                  Text(
                    l10n.bestScoreLabel(stars),
                    style: t.caption.copyWith(color: t.inkSoft),
                  ),
                  if (hasGhost) ...[
                    SizedBox(height: t.space2),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SplashBadge(label: l10n.ghostArcAvailable),
                    ),
                  ],
                  SizedBox(height: t.space2),
                  Row(
                    children: [
                      Text(
                        l10n.heatCardsTray,
                        style: t.label.copyWith(color: t.ink),
                      ),
                      const Spacer(),
                      if (heatCount > 0)
                        SplashBadge(label: l10n.heatBonusTotal(heatBonus)),
                      TextButton(
                        onPressed: widget.onOpenHeat,
                        child: Text(l10n.heat),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: t.space1,
                    children: progress.activeModifiers
                        .map(
                          (m) => SplashBadge(
                            label: l10n.modifierTitle(m),
                            kind: SplashBadgeKind.rare,
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          if (bestTime != null) ...[
            SizedBox(height: t.space2),
            Text(
              l10n.bestTimeSec(bestTime.toStringAsFixed(1)),
              style: t.caption.copyWith(color: t.inkSoft),
            ),
            if (medal != null)
              Text(
                _medalLabel(medal),
                style: t.label.copyWith(color: t.gold),
              ),
          ],
          SizedBox(height: t.space1),
          // Own Material so ink/splash isn't covered by GlassCard's DecoratedBox.
          Material(
            color: Colors.transparent,
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  key: const ValueKey('stage_race_ghost'),
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(l10n.raceMyGhost, style: t.caption),
                  value: _raceGhost,
                  onChanged: canRaceGhost
                      ? (v) => setState(() => _raceGhost = v)
                      : null,
                ),
                SwitchListTile.adaptive(
                  key: const ValueKey('stage_time_attack'),
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(l10n.timeAttack, style: t.caption),
                  value: _timeAttack,
                  onChanged: (v) => setState(() => _timeAttack = v),
                ),
              ],
            ),
          ),
          SizedBox(height: t.space2),
          SplashButton(
            key: const ValueKey('stage_card_play'),
            expanded: true,
            size: short ? SplashButtonSize.m : SplashButtonSize.l,
            onPressed: () => widget.onPlay(
              raceGhost: _raceGhost,
              timeAttack: _timeAttack,
            ),
            child: Text(l10n.playStage),
          ),
        ],
      ),
    );
  }
}

class _StarReqRow extends StatelessWidget {
  const _StarReqRow({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: EdgeInsets.only(bottom: t.space1),
      child: Row(
        children: [
          Icon(
            met ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            size: 18,
            color: met ? t.mint : t.inkSoft,
          ),
          SizedBox(width: t.space2),
          Expanded(
            child: Text(
              label,
              style: t.caption.copyWith(color: met ? t.ink : t.inkSoft),
            ),
          ),
        ],
      ),
    );
  }
}