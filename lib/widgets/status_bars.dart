import 'package:flutter/material.dart';
import '../l10n/l10n_ext.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';

/// Minimal top-center title + hearts + combo / mode badge.
class TopCenterBadge extends StatelessWidget {
  const TopCenterBadge({
    super.key,
    required this.level,
    required this.lives,
    required this.maxLives,
    required this.mode,
    this.endlessScore = 0,
    this.comboStreak = 0,
    this.blitzRemainingSec,
    this.blitzCleared = 0,
    this.partyTurnLabel,
    this.p1DuelFill,
    this.p2DuelFill,
    this.badgeLabelOverride,
  });

  final LevelConfig level;
  final int lives;
  final int maxLives;
  final GameMode mode;
  final int endlessScore;
  final int comboStreak;
  final double? blitzRemainingSec;
  final int blitzCleared;
  final String? partyTurnLabel;
  final double? p1DuelFill;
  final double? p2DuelFill;
  final String? badgeLabelOverride;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final levelTitle = l10n.levelTitle(level.index);
    final label = badgeLabelOverride ?? switch (mode) {
      GameMode.sandbox => levelTitle,
      GameMode.endless => l10n.endlessBadge(level.index, endlessScore),
      GameMode.blitz => l10n.blitzBadge(
          blitzCleared,
          (blitzRemainingSec ?? 60).ceil(),
        ),
      GameMode.daily => l10n.dailyStageLine(levelTitle),
      GameMode.stealth => l10n.stealthTitle(level.index, levelTitle),
      GameMode.partyPass => l10n.partyStageLine(
          partyTurnLabel ?? 'P1',
          levelTitle,
        ),
      GameMode.burstPuzzle => l10n.burstBadge(level.index),
      GameMode.bossRush => l10n.bossRushTitle(level.index, levelTitle),
      GameMode.splitDuel => l10n.duelFillLine(
          ((p1DuelFill ?? 0) * 100).round(),
          ((p2DuelFill ?? 0) * 100).round(),
        ),
      _ => l10n.stageLine(level.index, levelTitle),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.84),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.8),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                if (mode != GameMode.sandbox &&
                    mode != GameMode.blitz &&
                    mode != GameMode.splitDuel) ...[
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(maxLives, (i) {
                      final filled = i < lives;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1.5),
                        child: AnimatedScale(
                          scale: filled ? 1.0 : 0.8,
                          duration: const Duration(milliseconds: 180),
                          child: Icon(
                            filled
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 13,
                            color: filled ? AppColors.coral : AppColors.inkMuted,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ],
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          transitionBuilder: (child, anim) =>
              ScaleTransition(scale: anim, child: child),
          child: comboStreak >= 8
              ? Container(
                  key: ValueKey(comboStreak >= 20 ? 2 : 1),
                  margin: const EdgeInsets.only(left: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '${comboStreak}x',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Minimal top-right Patience bar + clean icon controls.
class PatienceAndPauseHud extends StatelessWidget {
  const PatienceAndPauseHud({
    super.key,
    required this.patience,
    required this.isFlowing,
    required this.onPause,
    required this.onQuickRestart,
    this.onFlipLid,
    this.lidOpen = true,
  });

  final double patience;
  final bool isFlowing;
  final VoidCallback onPause;
  final VoidCallback onQuickRestart;
  final VoidCallback? onFlipLid;
  final bool lidOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final urgent = patience < 0.34 && !isFlowing;
    final barColor = patience > 0.55
        ? AppColors.mint
        : (patience > 0.30 ? AppColors.gold : AppColors.coral);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.86),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: urgent
                  ? AppColors.coral
                  : AppColors.border.withValues(alpha: 0.8),
              width: urgent ? 1.6 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 68,
                height: 6,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Stack(
                    children: [
                      Container(color: AppColors.surfaceAlt),
                      AnimatedFractionallySizedBox(
                        duration: const Duration(milliseconds: 90),
                        alignment: Alignment.centerLeft,
                        widthFactor: patience.clamp(0.02, 1.0),
                        child: Container(color: barColor),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${(patience * 100).round()}%',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: urgent ? AppColors.coral : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
        if (onFlipLid != null) ...[
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onFlipLid,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: lidOpen ? AppColors.surface.withValues(alpha: 0.86) : AppColors.gold,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: lidOpen ? AppColors.border : AppColors.goldLip,
                ),
              ),
              child: Text(
                lidOpen ? l10n.lid : l10n.liftLid,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: lidOpen ? AppColors.ink : Colors.white,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(width: 6),
        _MiniIconBtn(
          icon: Icons.refresh_rounded,
          tooltip: l10n.quickRetry,
          onTap: onQuickRestart,
        ),
        const SizedBox(width: 5),
        _MiniIconBtn(
          icon: Icons.pause_rounded,
          tooltip: l10n.pause,
          onTap: onPause,
        ),
      ],
    );
  }
}

class _MiniIconBtn extends StatelessWidget {
  const _MiniIconBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surface.withValues(alpha: 0.86),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.8),
              ),
            ),
            child: Icon(icon, size: 17, color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}
