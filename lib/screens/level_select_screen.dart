import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../data/levels.dart';
import '../l10n/l10n_ext.dart';
import '../models/game_models.dart';
import '../services/ad_service.dart';
import '../services/shader_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../widgets/route_transitions.dart';
import 'game_screen.dart';

/// Ultra-minimal 6-Chapter Level Selector with swipeable chapters & clean footer banner.
class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({
    super.key,
    required this.progress,
    required this.soundService,
    required this.onProgressChanged,
    this.adService,
    this.shaderService,
  });

  final PlayerProgress progress;
  final SoundService soundService;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final AdService? adService;
  final ShaderService? shaderService;

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  late int _chapterIndex;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _chapterIndex = ((widget.progress.highestUnlockedLevel - 1) ~/ 6).clamp(0, 5);
    _pageController = PageController(initialPage: _chapterIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Color _chapterColor(int ch) {
    return switch (ch) {
      0 => AppColors.azure,
      1 => AppColors.mint,
      2 => AppColors.coral,
      3 => AppColors.violet,
      4 => AppColors.goldLip,
      _ => AppColors.azureLip,
    };
  }

  void _openHeatSheet(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final l10n = ctx.l10n;
          final active = widget.progress.activeModifiers;
          return AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text(l10n.heatCardsTitle),
            content: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ChallengeModifier.values.map((m) {
                final on = active.contains(m);
                return FilterChip(
                  selected: on,
                  label: Text(
                    '${l10n.modifierTitle(m)}: ${l10n.modifierDesc(m)}',
                  ),
                  onSelected: (val) {
                    widget.soundService.playUiTap();
                    final next = {...active};
                    if (val) {
                      next.add(m);
                    } else {
                      next.remove(m);
                    }
                    widget.onProgressChanged(
                      widget.progress.copyWith(activeModifiers: next),
                    );
                    setModalState(() {});
                  },
                );
              }).toList(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(l10n.done),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final all = LevelCatalog.allCampaignAndPuzzles;
    final chapterCount = LevelCatalog.chapterTitles.length;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        toolbarHeight: 46,
        title: Text(
          l10n.stages,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _openHeatSheet(context),
            icon: Icon(
              Icons.whatshot_rounded,
              size: 16,
              color: widget.progress.activeModifiers.isNotEmpty
                  ? AppColors.coral
                  : AppColors.inkMuted,
            ),
            label: Text(
              widget.progress.activeModifiers.isEmpty
                  ? l10n.heat
                  : l10n.heatCount(widget.progress.activeModifiers.length),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '★ ${widget.progress.totalStars}',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppColors.inkSecondary,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Clean underline chapter tabs (5 chapters incl. Trick & Dual!)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(chapterCount, (ch) {
                    final active = ch == _chapterIndex;
                    final col = _chapterColor(ch);
                    return GestureDetector(
                      onTap: () {
                        widget.soundService.playUiTap();
                        setState(() => _chapterIndex = ch);
                        _pageController.animateToPage(
                          ch,
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOutCubic,
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.only(right: 18),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: active ? col : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                        ),
                        child: Text(
                          l10n.chapterTitle(ch),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                active ? FontWeight.w900 : FontWeight.w600,
                            color: active ? AppColors.ink : AppColors.inkMuted,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),

            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: chapterCount,
                onPageChanged: (ch) => setState(() => _chapterIndex = ch),
                itemBuilder: (context, ch) {
                  final startIdx = ch * 6;
                  final endIdx = (startIdx + 6).clamp(0, all.length);
                  final chapterLevels = all.sublist(startIdx, endIdx);
                  final accent = _chapterColor(ch);

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 600 ? 3 : 2;
                      const pad = 14.0;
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
                          final unlocked = lvl.index > 24 ||
                              lvl.index <= widget.progress.highestUnlockedLevel;
                          final stars =
                              widget.progress.starsByLevel[lvl.index] ?? 0;

                          final tile = _MinimalLevelTile(
                            level: lvl,
                            chapterColor: accent,
                            unlocked: unlocked,
                            stars: stars,
                            onTap: !unlocked
                                ? null
                                : () {
                                    widget.soundService.playUiTap();
                                    Navigator.of(context).push(
                                      splashPageRoute<void>(
                                        GameScreen(
                                          mode: GameMode.campaignSingle,
                                          initialLevelIndex: lvl.index,
                                          progress: widget.progress,
                                          soundService: widget.soundService,
                                          adService: widget.adService,
                                          shaderService: widget.shaderService,
                                          onProgressChanged:
                                              widget.onProgressChanged,
                                        ),
                                      ),
                                    );
                                  },
                          );

                          if (widget.progress.reducedMotion) return tile;
                          return tile
                              .animate()
                              .fadeIn(delay: (idx * 35).ms, duration: 200.ms)
                              .scale(
                                begin: const Offset(0.95, 0.95),
                                end: const Offset(1, 1),
                                duration: 200.ms,
                              );
                        },
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 6),
              child: SmoothPageIndicator(
                controller: _pageController,
                count: chapterCount,
                onDotClicked: (index) {
                  widget.soundService.playUiTap();
                  _pageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                  );
                },
                effect: ExpandingDotsEffect(
                  dotWidth: 6,
                  dotHeight: 6,
                  spacing: 6,
                  expansionFactor: 3.0,
                  activeDotColor: _chapterColor(_chapterIndex),
                  dotColor: AppColors.borderLip,
                ),
              ),
            ),
            if (widget.adService != null) widget.adService!.buildBannerAd(),
          ],
        ),
      ),
    );
  }
}

class _MinimalLevelTile extends StatelessWidget {
  const _MinimalLevelTile({
    required this.level,
    required this.chapterColor,
    required this.unlocked,
    required this.stars,
    required this.onTap,
  });

  final LevelConfig level;
  final Color chapterColor;
  final bool unlocked;
  final int stars;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: unlocked ? AppColors.surface : AppColors.surfaceAlt,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: unlocked
                  ? (stars == 3
                      ? AppColors.gold.withValues(alpha: 0.7)
                      : AppColors.border)
                  : AppColors.border,
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '${level.index}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: unlocked ? chapterColor : AppColors.inkMuted,
                    ),
                  ),
                  const Spacer(),
                  if (!unlocked)
                    const Icon(Icons.lock_outline_rounded,
                        size: 15, color: AppColors.inkMuted)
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
              const Spacer(),
              Text(
                context.l10n.levelTitle(level.index),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: unlocked ? AppColors.ink : AppColors.inkMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                context.l10n.worldLabel(level.index),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppColors.inkMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
