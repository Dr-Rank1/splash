import 'package:flutter/material.dart';

import '../data/levels.dart';
import '../models/game_models.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import 'game_screen.dart';

/// Clean 4-Chapter Level Selector displaying 6 spacious stage cards per chapter.
class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({
    super.key,
    required this.progress,
    required this.soundService,
    required this.onProgressChanged,
  });

  final PlayerProgress progress;
  final SoundService soundService;
  final ValueChanged<PlayerProgress> onProgressChanged;

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  late int _chapterIndex; // 0..3

  @override
  void initState() {
    super.initState();
    _chapterIndex = ((widget.progress.highestUnlockedLevel - 1) ~/ 6).clamp(0, 3);
  }

  Color _chapterColor(int ch) {
    return switch (ch) {
      0 => AppColors.azure,
      1 => AppColors.mint,
      2 => AppColors.coral,
      _ => AppColors.violet,
    };
  }

  @override
  Widget build(BuildContext context) {
    final startIdx = _chapterIndex * 6;
    final chapterLevels = LevelCatalog.campaign.sublist(startIdx, startIdx + 6);
    final accent = _chapterColor(_chapterIndex);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        toolbarHeight: 46,
        title: const Text(
          '24-LEVEL CAMPAIGN',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.monetization_on_rounded,
                          color: AppColors.goldLip, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.progress.coins}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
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
                        '${widget.progress.totalStars}/${LevelCatalog.maxStars}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Clean 4-Chapter Filter Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(4, (ch) {
                    final active = ch == _chapterIndex;
                    final col = _chapterColor(ch);
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          widget.soundService.playUiTap();
                          setState(() => _chapterIndex = ch);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: active ? col : AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: active ? col : AppColors.border,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            LevelCatalog.chapterTitles[ch],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: active ? Colors.white : AppColors.inkSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),

            // 6 Spacious Cards Grid (3x2 on landscape, 2x3 on compact)
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 600 ? 3 : 2;
                  const pad = 12.0;
                  const spacing = 10.0;
                  final rows = (chapterLevels.length / cols).ceil();
                  final availW =
                      constraints.maxWidth - pad * 2 - spacing * (cols - 1);
                  final availH =
                      constraints.maxHeight - pad * 2 - spacing * (rows - 1);
                  final cellW = availW / cols;
                  final targetH = (availH / rows).clamp(90.0, 150.0);
                  final aspect = (cellW / targetH).clamp(1.4, 2.35);

                  return GridView.builder(
                    padding: const EdgeInsets.all(pad),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      crossAxisSpacing: spacing,
                      mainAxisSpacing: spacing,
                      childAspectRatio: aspect,
                    ),
                    itemCount: chapterLevels.length,
                    itemBuilder: (context, idx) {
                      final lvl = chapterLevels[idx];
                      final unlocked =
                          lvl.index <= widget.progress.highestUnlockedLevel;
                      final stars = widget.progress.starsByLevel[lvl.index] ?? 0;
                      final bestAcc =
                          widget.progress.bestAccuracyByLevel[lvl.index];
                      return _LevelTile(
                        level: lvl,
                        chapterColor: accent,
                        unlocked: unlocked,
                        stars: stars,
                        bestAcc: bestAcc,
                        onTap: !unlocked
                            ? null
                            : () {
                                widget.soundService.playUiTap();
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => GameScreen(
                                      mode: GameMode.campaignSingle,
                                      initialLevelIndex: lvl.index,
                                      progress: widget.progress,
                                      soundService: widget.soundService,
                                      onProgressChanged:
                                          widget.onProgressChanged,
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
          ],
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
    required this.onTap,
  });

  final LevelConfig level;
  final Color chapterColor;
  final bool unlocked;
  final int stars;
  final double? bestAcc;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: unlocked ? AppColors.surface : AppColors.surfaceAlt,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: unlocked
                  ? (stars == 3 ? AppColors.gold : AppColors.border)
                  : AppColors.border,
              width: stars == 3 ? 1.8 : 1.4,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: unlocked ? chapterColor : AppColors.borderLip,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      'L${level.index}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      LevelCatalog.worldLabelForLevel(level.index),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ),
                  if (!unlocked)
                    const Icon(Icons.lock_rounded,
                        size: 15, color: AppColors.inkMuted)
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(3, (i) {
                        return Icon(
                          i < stars
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 15,
                          color:
                              i < stars ? AppColors.gold : AppColors.borderLip,
                        );
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                level.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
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
                          : 'Target: ${level.targetKind.gaugeLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: bestAcc != null
                            ? AppColors.azureLip
                            : AppColors.inkMuted,
                      ),
                    ),
                  ),
                  if (level.startsWithLidClosed)
                    const Icon(Icons.pan_tool_alt_rounded,
                        size: 13, color: AppColors.coral),
                  if (level.toiletSlideAmplitude > 0)
                    const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Icon(Icons.swap_horiz_rounded,
                          size: 14, color: AppColors.mint),
                    ),
                  if (level.physics.draft.abs() > 0.1)
                    const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Icon(Icons.air_rounded,
                          size: 13, color: AppColors.azure),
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
