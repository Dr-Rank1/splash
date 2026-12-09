import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../ui/ui.dart';

/// Last-8-weeks daily activity heat-map from capped [dailyHistory] keys.
class StreakHeatmap extends StatelessWidget {
  const StreakHeatmap({super.key, required this.dailyHistory});

  final List<String> dailyHistory;

  static const int _weeks = 8;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final active = dailyHistory.toSet();
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day)
        .subtract(Duration(days: (_weeks * 7) - 1));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.profileStreakHeatmap, style: t.label),
        SizedBox(height: t.space2),
        LayoutBuilder(
          builder: (context, constraints) {
            final cell = ((constraints.maxWidth - (_weeks - 1) * 3) / _weeks)
                .clamp(8.0, 14.0);
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var w = 0; w < _weeks; w++) ...[
                  if (w > 0) const SizedBox(width: 3),
                  Column(
                    children: [
                      for (var d = 0; d < 7; d++) ...[
                        if (d > 0) const SizedBox(height: 3),
                        Builder(
                          builder: (_) {
                            final day = start.add(Duration(days: w * 7 + d));
                            final key =
                                '${day.year}-${day.month}-${day.day}';
                            final on = active.contains(key);
                            return Container(
                              width: cell,
                              height: cell,
                              decoration: BoxDecoration(
                                color: on
                                    ? t.mint
                                    : t.glassBorder.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
