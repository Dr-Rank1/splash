import 'package:flutter/material.dart';
import '../l10n/l10n_ext.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';

/// Ultra-minimal top-left translucent pill showing active physics ratios.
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
    final l10n = context.l10n;
    final hasExtra =
        physics.draft.abs() >= 0.08 || physics.grogginess >= 0.1 || surgeFlash;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: surgeFlash
              ? AppColors.gold
              : AppColors.border.withValues(alpha: 0.8),
          width: surgeFlash ? 1.8 : 1.0,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MiniMetric('G', '${physics.density.toStringAsFixed(1)}x', AppColors.goldLip),
              const SizedBox(width: 8),
              _MiniMetric('P', '${physics.thrust.toStringAsFixed(1)}x', AppColors.azureLip),
              const SizedBox(width: 8),
              _MiniMetric('S', '${(physics.spread * 100).round()}%', AppColors.coral),
            ],
          ),
          if (hasExtra) ...[
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (surgeFlash)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _MiniMetric(l10n.hudSurge, '!', AppColors.goldLip),
                  ),
                if (physics.draft.abs() >= 0.08)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _MiniMetric(
                      physics.draft < 0 ? l10n.hudWindLeft : l10n.hudWindRight,
                      '${(physics.draft.abs() * 100).round()}%',
                      AppColors.mintLip,
                    ),
                  ),
                if (physics.grogginess >= 0.1)
                  _MiniMetric(
                    l10n.hudSway,
                    '${(physics.grogginess * 100).round()}%',
                    AppColors.violet,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric(this.label, this.value, this.color);

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label ',
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: AppColors.inkMuted,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ],
    );
  }
}
