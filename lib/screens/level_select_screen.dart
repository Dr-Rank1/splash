import 'package:flutter/material.dart';

import '../data/levels.dart';
import '../models/game_models.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import 'game_screen.dart';

/// 4-World 16-Level campaign grid with chapter theme color badges & full fit.
class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({
    super.key,
    required this.progress,
    required this.soundService,
    required this.onProgressChanged,
  });

  final PlayerProgress progress;
  final SoundService soundService;
  final ValueChanged<PlayerProgress> onProgressChanged;

  Color _chapterColor(int index) {
    if (index <= 4) return AppColors.azure;
    if (index <= 8) return AppColors.mint;
    if (index <= 12) return AppColors.coral;
    return AppColors.violet;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        toolbarHeight: 46,
        title: const Text(
          '16-LEVEL CAMPAIGN',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded,
                        color: AppColors.gold, size: 17),
                    const SizedBox(width: 4),
                    Text(
                      '${progress.totalStars} / ${LevelCatalog.maxStars}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 740
                ? 4
                : (constraints.maxWidth >= 520 ? 3 : 2);
            const pad = 10.0;
            const spacing = 8.0;
            final rows = (LevelCatalog.campaign.length / cols).ceil();
            final availW = constraints.maxWidth - pad * 2 - spacing * (cols - 1);
            final availH =
                constraints.maxHeight - pad * 2 - spacing * (rows - 1);
            final cellW = availW / cols;
            final targetH = (availH / rows).clamp(72.0, 128.0);
            final aspect = constraints.maxHeight <= 440 && cols == 4
                ? (cellW / targetH).clamp(1.6, 2.7)
                : 1.58;

            return GridView.builder(
              padding: const EdgeInsets.all(pad),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: aspect,
              ),
              itemCount: LevelCatalog.campaign.length,
              itemBuilder: (context, idx) {
                final lvl = LevelCatalog.campaign[idx];
                final unlocked = lvl.index <= progress.highestUnlockedLevel;
                final stars = progress.starsByLevel[lvl.index] ?? 0;
                final bestAcc = progress.bestAccuracyByLevel[lvl.index];
                return _LevelTile(
                  level: lvl,
                  chapterColor: _chapterColor(lvl.index),
                  unlocked: unlocked,
                  stars: stars,
                  bestAcc: bestAcc,
                  compact: aspect > 2.1,
                  onTap: !unlocked
                      ? null
                      : () {
                          soundService.playUiTap();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => GameScreen(
                                mode: GameMode.campaignSingle,
                                initialLevelIndex: lvl.index,
                                progress: progress,
                                soundService: soundService,
                                onProgressChanged: onProgressChanged,
                              ),
                            ),
                          );
                        },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.level,
    required this.chapterColor,
    required this.unlocked,
    required this.stars,
    required this.bestAcc,
    required this.compact,
    required this.onTap,
  });

  final LevelConfig level;
  final Color chapterColor;
  final bool unlocked;
  final int stars;
  final double? bestAcc;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: unlocked ? AppColors.surface : AppColors.surfaceAlt,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 10,
            vertical: compact ? 6 : 9,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: unlocked
                  ? (stars == 3 ? AppColors.gold : AppColors.border)
                  : AppColors.border,
              width: stars == 3 ? 1.8 : 1.3,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: unlocked ? chapterColor : AppColors.borderLip,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'L${level.index}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (!unlocked)
                    const Icon(Icons.lock_rounded,
                        size: 14, color: AppColors.inkMuted)
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(3, (i) {
                        return Icon(
                          i < stars
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 14,
                          color:
                              i < stars ? AppColors.gold : AppColors.borderLip,
                        );
                      }),
                    ),
                ],
              ),
              SizedBox(height: compact ? 3 : 5),
              Text(
                level.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 11.5 : 12.5,
                  fontWeight: FontWeight.w800,
                  color: unlocked ? AppColors.ink : AppColors.inkMuted,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      bestAcc != null
                          ? 'Best ${(bestAcc! * 100).round()}%'
                          : (unlocked
                              ? LevelCatalog.chapterNameForLevel(level.index)
                              : 'Locked'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: bestAcc != null
                            ? AppColors.azureLip
                            : AppColors.inkMuted,
                      ),
                    ),
                  ),
                  if (level.startsWithLidClosed)
                    const Icon(Icons.pan_tool_alt_rounded,
                        size: 12, color: AppColors.coral),
                  if (level.toiletSlideAmplitude > 0)
                    const Padding(
                      padding: EdgeInsets.only(left: 3),
                      child: Icon(Icons.swap_horiz_rounded,
                          size: 13, color: AppColors.mint),
                    ),
                  if (level.physics.draft.abs() > 0.1)
                    const Padding(
                      padding: EdgeInsets.only(left: 3),
                      child: Icon(Icons.air_rounded,
                          size: 12, color: AppColors.azure),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
