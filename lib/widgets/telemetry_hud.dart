import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';

/// Compact sleek top-left pill displaying active level physics conditions.
class TelemetryHud extends StatelessWidget {
  const TelemetryHud({
    super.key,
    required this.physics,
    required this.surgeFlash,
    this.compact = false,
  });

  final PhysicsParams physics;
  final bool surgeFlash;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final borderColor = surgeFlash ? AppColors.gold : AppColors.border;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 11,
        vertical: compact ? 6 : 7,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: surgeFlash ? 2.0 : 1.5),
        boxShadow: const [
          BoxShadow(color: AppColors.border, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PillTag(
                label: 'DEN',
                value: '${physics.density.toStringAsFixed(1)}x',
                color: AppColors.gold,
              ),
              const SizedBox(width: 5),
              _PillTag(
                label: 'THR',
                value: '${physics.thrust.toStringAsFixed(1)}x',
                color: AppColors.azure,
              ),
              const SizedBox(width: 5),
              _PillTag(
                label: 'SPR',
                value: '${(physics.spread * 100).round()}%',
                color: AppColors.coral,
              ),
            ],
          ),
          if (physics.draft.abs() >= 0.08 ||
              physics.grogginess >= 0.1 ||
              surgeFlash) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (surgeFlash)
                  const Padding(
                    padding: EdgeInsets.only(right: 6),
                    child: _PillTag(
                      label: 'SURGE',
                      value: 'SHIFT!',
                      color: AppColors.goldLip,
                    ),
                  ),
                if (physics.draft.abs() >= 0.08)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _PillTag(
                      label: physics.draft < 0 ? 'HEADWIND' : 'TAILWIND',
                      value: '${(physics.draft.abs() * 100).round()}%',
                      color: AppColors.mint,
                    ),
                  ),
                if (physics.grogginess >= 0.1)
                  _PillTag(
                    label: 'SWAY',
                    value: '${(physics.grogginess * 100).round()}%',
                    color: AppColors.violet,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PillTag extends StatelessWidget {
  const _PillTag({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label ',
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: AppColors.inkSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
