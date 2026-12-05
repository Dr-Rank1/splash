import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';

/// Top-center level badge + hearts + combo streak pill.
class TopCenterBadge extends StatelessWidget {
  const TopCenterBadge({
    super.key,
    required this.level,
    required this.lives,
    required this.maxLives,
    required this.mode,
    this.endlessScore = 0,
    this.comboStreak = 0,
  });

  final LevelConfig level;
  final int lives;
  final int maxLives;
  final GameMode mode;
  final int endlessScore;
  final int comboStreak;

  @override
  Widget build(BuildContext context) {
    final label = mode == GameMode.sandbox
        ? 'PHYSICS LAB'
        : mode == GameMode.endless
            ? 'ENDLESS #${level.index} • $endlessScore'
            : '${level.index}. ${level.title}';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border, width: 1.5),
              boxShadow: const [
                BoxShadow(color: AppColors.border, offset: Offset(0, 2)),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                if (mode != GameMode.sandbox) ...[
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(maxLives, (i) {
                      final filled = i < lives;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1.5),
                        child: Icon(
                          filled
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 15,
                          color: filled ? AppColors.coral : AppColors.inkMuted,
                        ),
                      );
                    }),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (comboStreak >= 8) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.gold,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.goldLip, width: 1.5),
            ),
            child: Text(
              'STREAK ${comboStreak}x',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Top-right Patience meter, Lift Lid shortcut, Quick Restart, and Pause buttons.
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
    final urgent = patience < 0.34 && !isFlowing;
    final barColor = patience > 0.55
        ? AppColors.mint
        : (patience > 0.30 ? AppColors.gold : AppColors.coral);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: urgent ? AppColors.coral : AppColors.border,
              width: urgent ? 2.0 : 1.5,
            ),
            boxShadow: const [
              BoxShadow(color: AppColors.border, offset: Offset(0, 2)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    urgent
                        ? Icons.warning_amber_rounded
                        : Icons.hourglass_bottom_rounded,
                    size: 13,
                    color: barColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isFlowing
                        ? 'RELIEF'
                        : (urgent ? 'HURRY!' : 'PATIENCE'),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                      color: barColor,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${(patience * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Container(
                width: 106,
                height: 7,
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: patience.clamp(0.02, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (onFlipLid != null) ...[
          const SizedBox(width: 6),
          Material(
            color: lidOpen ? AppColors.surface : AppColors.gold,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: onFlipLid,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: lidOpen ? AppColors.border : AppColors.goldLip,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      lidOpen
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.pan_tool_alt_rounded,
                      size: 16,
                      color: lidOpen ? AppColors.ink : Colors.white,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      lidOpen ? 'LID UP' : 'LIFT LID',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: lidOpen ? AppColors.ink : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        const SizedBox(width: 6),
        _HudIconButton(
          icon: Icons.refresh_rounded,
          tooltip: 'Quick Retry',
          onTap: onQuickRestart,
        ),
        const SizedBox(width: 6),
        _HudIconButton(
          icon: Icons.pause_rounded,
          tooltip: 'Pause',
          onTap: onPause,
        ),
      ],
    );
  }
}

class _HudIconButton extends StatelessWidget {
  const _HudIconButton({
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
        color: AppColors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Icon(icon, size: 19, color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}
