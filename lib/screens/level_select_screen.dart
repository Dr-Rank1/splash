import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../config/economy_config.dart';
import '../data/levels.dart';
import '../l10n/l10n_ext.dart';
import '../live/live_services.dart';
import '../models/game_models.dart';
import '../services/ad_service.dart';
import '../services/music_service.dart';
import '../services/shader_service.dart';
import '../services/sound_service.dart';
import '../ui/components/splash_bottom_sheet.dart';
import '../ui/components/splash_icon_button.dart';
import '../ui/tokens/splash_tokens.dart';
import '../widgets/route_transitions.dart';
import 'game_screen.dart';
import 'level_select/chapter_map_page.dart';
import 'level_select/heat_cards_sheet.dart';
import 'level_select/stage_card.dart';

/// Illustrated chapter map level selector (unlock/star logic unchanged).
class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({
    super.key,
    required this.progress,
    required this.soundService,
    this.musicService,
    required this.onProgressChanged,
    this.adService,
    this.shaderService,
    this.liveServices,
  });

  final PlayerProgress progress;
  final SoundService soundService;
  final MusicService? musicService;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final AdService? adService;
  final ShaderService? shaderService;
  final LiveServices? liveServices;

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  late int _chapterIndex;
  late final PageController _pageController;
  LevelConfig? _selected;

  int get _focusLevel => widget.progress.highestUnlockedLevel.clamp(
        1,
        LevelCatalog.allCampaignAndPuzzles.length,
      );

  @override
  void initState() {
    super.initState();
    _chapterIndex = LevelCatalog.chapterIndexForLevel(_focusLevel);
    _pageController = PageController(initialPage: _chapterIndex);
    final focus = LevelCatalog.forCampaignIndex(_focusLevel);
    _selected = focus;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  LinearGradient _chapterGradient(int ch, SplashTokens t) {
    return switch (ch % 6) {
      0 => LinearGradient(
          colors: [
            t.azure.withValues(alpha: 0.35),
            t.aqua.withValues(alpha: 0.18),
          ],
        ),
      1 => LinearGradient(
          colors: [
            t.mint.withValues(alpha: 0.35),
            t.azure.withValues(alpha: 0.18),
          ],
        ),
      2 => LinearGradient(
          colors: [
            t.coral.withValues(alpha: 0.32),
            t.gold.withValues(alpha: 0.16),
          ],
        ),
      3 => LinearGradient(
          colors: [
            t.violet.withValues(alpha: 0.35),
            t.azure.withValues(alpha: 0.16),
          ],
        ),
      4 => LinearGradient(
          colors: [
            t.gold.withValues(alpha: 0.35),
            t.coral.withValues(alpha: 0.16),
          ],
        ),
      _ => LinearGradient(
          colors: [
            t.azureDeep.withValues(alpha: 0.35),
            t.violet.withValues(alpha: 0.16),
          ],
        ),
    };
  }

  IconData _chapterIcon(int ch) => switch (ch % 6) {
        0 => Icons.wb_sunny_rounded,
        1 => Icons.waves_rounded,
        2 => Icons.terrain_rounded,
        3 => Icons.emoji_events_rounded,
        4 => Icons.stars_rounded,
        _ => Icons.science_rounded,
      };

  void _goChapter(int ch) {
    final count = LevelCatalog.chapterCount;
    final next = ch.clamp(0, count - 1);
    widget.soundService.playUiTap();
    setState(() => _chapterIndex = next);
    _pageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _openHeat() {
    widget.soundService.playUiTap();
    showHeatCardsSheet(
      context: context,
      progress: widget.progress,
      onProgressChanged: widget.onProgressChanged,
      onTapSfx: widget.soundService.playUiTap,
    );
  }

  void _claimChest(int chapterIndex, int threshold) {
    final key = EconomyConfig.chestKey(chapterIndex, threshold);
    if (widget.progress.claimedChapterChests.contains(key)) return;
    widget.soundService.playUiTap();
    final supplies = {...widget.progress.supplies};
    var coins = widget.progress.coins;
    if (threshold == EconomyConfig.chapterChestMidStars) {
      coins += EconomyConfig.chapterChestMidCoins;
    } else {
      coins += EconomyConfig.chapterChestFullCoins;
      final supply = EconomyConfig.chapterChestFullSupply;
      supplies[supply] = ((supplies[supply] ?? 0) + 1).clamp(0, supply.maxStock);
    }
    widget.onProgressChanged(
      widget.progress.copyWith(
        coins: coins,
        supplies: supplies,
        claimedChapterChests: {...widget.progress.claimedChapterChests, key},
      ),
    );
  }

  void _playLevel(
    LevelConfig level, {
    bool raceGhost = false,
    bool timeAttack = false,
  }) {
    widget.soundService.playUiTap();
    Navigator.of(context).push(
      waterWipePageRoute<void>(
        GameScreen(
          mode: GameMode.campaignSingle,
          initialLevelIndex: level.index,
          progress: widget.progress,
          soundService: widget.soundService,
          musicService: widget.musicService,
          adService: widget.adService,
          shaderService: widget.shaderService,
          liveServices: widget.liveServices,
          onProgressChanged: widget.onProgressChanged,
          raceGhost: raceGhost,
          timeAttack: timeAttack,
        ),
        reducedMotion: widget.progress.reducedMotion,
      ),
    );
  }

  Future<void> _showStageSheet(LevelConfig level) async {
    setState(() => _selected = level);
    final wide = MediaQuery.sizeOf(context).width >= 700;
    if (wide) return;
    await showSplashBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: SizedBox(
          height: MediaQuery.sizeOf(ctx).height * 0.72,
          child: StageCard(
            level: level,
            progress: widget.progress,
            onPlay: ({required bool raceGhost, required bool timeAttack}) {
              Navigator.pop(ctx);
              _playLevel(level, raceGhost: raceGhost, timeAttack: timeAttack);
            },
            onOpenHeat: _openHeat,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final chapterCount = LevelCatalog.chapterCount;
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 700;
    final short = size.height < 440;
    final iconSize = short ? 40.0 : 48.0;
    final stageCardWidth = size.width >= 900
        ? 320.0
        : size.width >= 700
            ? 260.0
            : 220.0;

    return Scaffold(
      backgroundColor: t.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                t.space1,
                short ? t.space1 : t.space2,
                t.space2,
                0,
              ),
              child: Row(
                children: [
                  SplashIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: l10n.cancel,
                    size: iconSize,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  SizedBox(width: t.space1),
                  Expanded(
                    child: Text(
                      l10n.stages,
                      style: (short ? t.title : t.h2).copyWith(color: t.ink),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SplashIconButton(
                    icon: Icons.whatshot_rounded,
                    size: iconSize,
                    tooltip: widget.progress.activeModifiers.isEmpty
                        ? l10n.heat
                        : l10n.heatCount(
                            widget.progress.activeModifiers.length,
                          ),
                    onPressed: _openHeat,
                  ),
                  SizedBox(width: t.space1),
                  Text(
                    '★ ${l10n.starProgress(widget.progress.totalStars, LevelCatalog.maxStars)}',
                    style: t.label.copyWith(
                      color: t.inkSoft,
                      fontSize: short ? 12 : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(height: short ? t.space1 : t.space2),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: t.space2),
              child: Row(
                children: [
                  SplashIconButton(
                    icon: Icons.chevron_left_rounded,
                    size: iconSize,
                    tooltip: l10n.previousChapter,
                    onPressed: _chapterIndex > 0
                        ? () => _goChapter(_chapterIndex - 1)
                        : null,
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(chapterCount, (ch) {
                          final active = ch == _chapterIndex;
                          return Padding(
                            padding: EdgeInsets.only(right: t.space1),
                            child: ChoiceChip(
                              selected: active,
                              visualDensity: short
                                  ? VisualDensity.compact
                                  : VisualDensity.standard,
                              avatar: Icon(_chapterIcon(ch), size: 14),
                              label: Text(
                                short
                                    ? 'Ch.${ch + 1}'
                                    : l10n.chapterTitle(ch),
                                style: TextStyle(fontSize: short ? 11 : 13),
                              ),
                              onSelected: (_) => _goChapter(ch),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                  SplashIconButton(
                    icon: Icons.chevron_right_rounded,
                    size: iconSize,
                    tooltip: l10n.nextChapter,
                    onPressed: _chapterIndex < chapterCount - 1
                        ? () => _goChapter(_chapterIndex + 1)
                        : null,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(short ? t.space2 : t.space3),
                child: Row(
                  children: [
                    Expanded(
                      flex: wide ? 6 : 1,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: chapterCount,
                        onPageChanged: (ch) =>
                            setState(() => _chapterIndex = ch),
                        itemBuilder: (context, ch) {
                          return ChapterMapPage(
                            chapterIndex: ch,
                            progress: widget.progress,
                            gradient: _chapterGradient(ch, t),
                            selectedLevelIndex: _selected?.index,
                            focusLevelIndex: _focusLevel,
                            onSelectLevel: _showStageSheet,
                            onClaimChest: (threshold) =>
                                _claimChest(ch, threshold),
                          );
                        },
                      ),
                    ),
                    if (wide && _selected != null) ...[
                      SizedBox(width: t.space2),
                      SizedBox(
                        width: stageCardWidth,
                        child: StageCard(
                          level: _selected!,
                          progress: widget.progress,
                          onPlay: ({
                            required bool raceGhost,
                            required bool timeAttack,
                          }) =>
                              _playLevel(
                            _selected!,
                            raceGhost: raceGhost,
                            timeAttack: timeAttack,
                          ),
                          onOpenHeat: _openHeat,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SmoothPageIndicator(
              controller: _pageController,
              count: chapterCount,
              onDotClicked: _goChapter,
              effect: ExpandingDotsEffect(
                dotWidth: short ? 8 : 7,
                dotHeight: short ? 8 : 7,
                spacing: 8,
                expansionFactor: 3,
                activeDotColor: t.azure,
                dotColor: t.line,
              ),
            ),
            SizedBox(height: short ? t.space1 : t.space2),
            if (widget.adService != null)
              widget.adService!.buildBannerAd(progress: widget.progress),
          ],
        ),
      ),
    );
  }
}
