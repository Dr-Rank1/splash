import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/components/splash_badge.dart';
import '../../ui/tokens/splash_tokens.dart';

enum HomeModeId { stages, endless, daily, arcade, lab, duel, challenge }

/// Horizontally snapping mode cards under PLAY.
class HomeModeCarousel extends StatelessWidget {
  const HomeModeCarousel({
    super.key,
    required this.progress,
    required this.onSelected,
    this.height = 124,
  });

  final PlayerProgress progress;
  final void Function(HomeModeId id, Offset? origin) onSelected;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    final dailyDone = progress.dailyCompletedDate == today;
    final hoursLeft = 24 - now.hour;

    final cards = <_ModeCardData>[
      _ModeCardData(
        id: HomeModeId.stages,
        title: l10n.stages,
        description: l10n.modeStagesDesc,
        icon: Icons.map_rounded,
        gradient: t.heroGradient,
        record: l10n.modeBestRecord('${progress.totalStars}★'),
        isNew: progress.highestUnlockedLevel <= 2,
      ),
      _ModeCardData(
        id: HomeModeId.endless,
        title: l10n.endless,
        description: l10n.modeEndlessDesc,
        icon: Icons.all_inclusive_rounded,
        gradient: LinearGradient(colors: [t.gold, t.goldDeep]),
        record: progress.endlessBestScore > 0
            ? l10n.modeBestRecord('${progress.endlessBestScore}')
            : null,
      ),
      _ModeCardData(
        id: HomeModeId.daily,
        title: l10n.daily,
        description: l10n.modeDailyDesc,
        icon: Icons.local_fire_department_rounded,
        gradient: LinearGradient(colors: [t.coral, t.goldDeep]),
        record: progress.dailyStreakCount > 0
            ? l10n.modeDailyStreakChip(progress.dailyStreakCount)
            : (dailyDone
                ? l10n.modeDailyCountdown(hoursLeft.clamp(1, 24))
                : l10n.modeDailyReady),
        showFlame: progress.dailyStreakCount > 0,
        locked: false,
      ),
      _ModeCardData(
        id: HomeModeId.arcade,
        title: l10n.arcade,
        description: l10n.modeArcadeDesc,
        icon: Icons.grid_view_rounded,
        gradient: LinearGradient(colors: [t.violet, t.azureDeep]),
      ),
      _ModeCardData(
        id: HomeModeId.lab,
        title: 'Level Studio',
        description: 'Build, verify, and share custom courses',
        icon: Icons.science_rounded,
        gradient: LinearGradient(colors: [t.mint, t.azure]),
      ),
      _ModeCardData(
        id: HomeModeId.duel,
        title: l10n.splitDuel,
        description: l10n.modeDuelDesc,
        icon: Icons.sports_kabaddi_rounded,
        gradient: LinearGradient(colors: [t.aqua, t.violet]),
      ),
      _ModeCardData(
        id: HomeModeId.challenge,
        title: 'Challenge',
        description: 'Paste a friend’s code and race their seeded run',
        icon: Icons.groups_rounded,
        gradient: LinearGradient(colors: [t.mint, t.gold]),
      ),
    ];

    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const PageScrollPhysics(),
        itemCount: cards.length,
        separatorBuilder: (_, _) => SizedBox(width: t.space2),
        itemBuilder: (context, i) {
          final card = cards[i];
          return _ModeCard(
            key: ValueKey('home_mode_${card.id.name}'),
            data: card,
            width: 156,
            badgeNew: l10n.badgeNew,
            badgeLocked: l10n.badgeLocked,
            onSelected: (origin) => onSelected(card.id, origin),
          );
        },
      ),
    );
  }
}

class _ModeCardData {
  const _ModeCardData({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.gradient,
    this.record,
    this.isNew = false,
    this.locked = false,
    this.showFlame = false,
  });

  final HomeModeId id;
  final String title;
  final String description;
  final IconData icon;
  final Gradient gradient;
  final String? record;
  final bool isNew;
  final bool locked;
  final bool showFlame;
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    super.key,
    required this.data,
    required this.width,
    required this.onSelected,
    required this.badgeNew,
    required this.badgeLocked,
  });

  final _ModeCardData data;
  final double width;
  final void Function(Offset? origin) onSelected;
  final String badgeNew;
  final String badgeLocked;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: '${data.title}. ${data.description}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: data.locked
              ? null
              : () {
                  final box = context.findRenderObject() as RenderBox?;
                  final origin =
                      box?.localToGlobal(box.size.center(Offset.zero));
                  onSelected(origin);
                },
          borderRadius: BorderRadius.circular(t.radiusMd),
          child: Ink(
            width: width,
            padding: EdgeInsets.all(t.space2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(t.radiusMd),
              gradient: data.gradient,
              boxShadow: t.shadowColored(t.azureDeep.withValues(alpha: 0.35)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(data.icon, color: Colors.white, size: 20),
                    const SizedBox(width: 48),
                    if (data.isNew)
                      SplashBadge(label: badgeNew)
                    else if (data.locked)
                      SplashBadge(
                        label: badgeLocked,
                        kind: SplashBadgeKind.locked,
                      ),
                  ],
                ),
                SizedBox(height: t.space2),
                Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.label.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    height: 1.1,
                  ),
                ),
                Text(
                  data.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.caption.copyWith(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 10,
                    height: 1.1,
                  ),
                ),
                if (data.record != null) ...[
                  SizedBox(height: 2),
                  Text(
                    data.record!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.caption.copyWith(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }
}
