import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';

/// Top-left crisp white card displaying the active physics variables.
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
        vertical: compact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: surgeFlash ? 2.0 : 1.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.border,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                surgeFlash ? Icons.bolt_rounded : Icons.tune_rounded,
                size: 13,
                color: surgeFlash ? AppColors.gold : AppColors.azure,
              ),
              const SizedBox(width: 4),
              Text(
                surgeFlash ? 'PRESSURE SURGE!' : 'CONDITIONS',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                  color: surgeFlash ? AppColors.goldLip : AppColors.inkSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          _MetricRow(
            label: 'DENSITY',
            valueLabel: '${physics.density.toStringAsFixed(2)}x',
            norm: ((physics.density - 0.5) / 1.5).clamp(0.05, 1.0),
            color: AppColors.gold,
            compact: compact,
          ),
          const SizedBox(height: 3),
          _MetricRow(
            label: 'THRUST',
            valueLabel: '${physics.thrust.toStringAsFixed(2)}x',
            norm: ((physics.thrust - 0.5) / 1.4).clamp(0.05, 1.0),
            color: AppColors.azure,
            compact: compact,
          ),
          const SizedBox(height: 3),
          _MetricRow(
            label: 'SPREAD',
            valueLabel: '${(physics.spread * 100).round()}%',
            norm: physics.spread.clamp(0.05, 1.0),
            color: AppColors.coral,
            compact: compact,
          ),
          if (physics.draft.abs() >= 0.08) ...[
            const SizedBox(height: 3),
            _MetricRow(
              label: physics.draft < 0 ? 'HEADWIND' : 'TAILWIND',
              valueLabel: '${(physics.draft.abs() * 100).round()}%',
              norm: physics.draft.abs().clamp(0.08, 1.0),
              color: AppColors.mint,
              compact: compact,
            ),
          ],
          if (physics.grogginess >= 0.1) ...[
            const SizedBox(height: 3),
            _MetricRow(
              label: 'SWAY',
              valueLabel: '${(physics.grogginess * 100).round()}%',
              norm: physics.grogginess.clamp(0.1, 1.0),
              color: AppColors.violet,
              compact: compact,
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.valueLabel,
    required this.norm,
    required this.color,
    required this.compact,
  });

  final String label;
  final String valueLabel;
  final double norm;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final barW = compact ? 52.0 : 66.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: compact ? 58 : 66,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: AppColors.inkSecondary,
              letterSpacing: 0.3,
            ),
          ),
        ),
        Container(
          width: barW,
          height: 6,
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(4),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: norm,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 34,
          child: Text(
            valueLabel,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
