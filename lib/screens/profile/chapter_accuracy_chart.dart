import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../data/levels.dart';
import '../../l10n/l10n_ext.dart';
import '../../ui/ui.dart';

/// Animated chapter accuracy bars derived from [LevelCatalog].
class ChapterAccuracyChart extends StatelessWidget {
  const ChapterAccuracyChart({
    super.key,
    required this.bestAccuracyByLevel,
    this.reducedMotion = false,
  });

  final Map<int, double> bestAccuracyByLevel;
  final bool reducedMotion;

  static const List<Color> _chapterColors = [
    Color(0xFF38BDF8),
    Color(0xFF34D399),
    Color(0xFFF87171),
    Color(0xFFA78BFA),
    Color(0xFFFBBF24),
    Color(0xFF60A5FA),
    Color(0xFFFB7185),
    Color(0xFF2DD4BF),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final chapters = LevelCatalog.chapterCount;
    final per = LevelCatalog.stagesPerChapter;
    final groups = List.generate(chapters, (ch) {
      var sum = 0.0;
      var count = 0;
      for (var offset = 1; offset <= per; offset++) {
        final acc = bestAccuracyByLevel[ch * per + offset];
        if (acc != null) {
          sum += acc;
          count++;
        }
      }
      final avgPct = count == 0 ? 0.0 : (sum / count) * 100.0;
      return BarChartGroupData(
        x: ch,
        barRods: [
          BarChartRodData(
            toY: avgPct.clamp(0.0, 100.0),
            width: chapters > 6 ? 10 : 15,
            color: _chapterColors[ch % _chapterColors.length],
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: 100,
              color: t.glassBorder.withValues(alpha: 0.35),
            ),
          ),
        ],
      );
    });

    return SizedBox(
      height: 118,
      child: BarChart(
        BarChartData(
          minY: 0,
          maxY: 100,
          barGroups: groups,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 50,
            getDrawingHorizontalLine: (_) => FlLine(
              color: t.glassBorder,
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                interval: 50,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  space: 4,
                  child: Text(
                    '${value.toInt()}%',
                    style: t.caption.copyWith(fontSize: 9.5),
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  space: 4,
                  child: Text(
                    'C${value.toInt() + 1}',
                    style: t.caption.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: t.inkSoft,
                    ),
                  ),
                ),
              ),
            ),
          ),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => t.ink,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final l10n = context.l10n;
                return BarTooltipItem(
                  '${l10n.chapterTitle(group.x)}: ${rod.toY.round()}%',
                  TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                );
              },
            ),
          ),
        ),
        duration: reducedMotion
            ? Duration.zero
            : const Duration(milliseconds: 600),
      ),
    );
  }
}
