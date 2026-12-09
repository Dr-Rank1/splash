import 'dart:math' as math;

import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_physics/flutter_physics.dart';
import 'package:flutter_tilt/flutter_tilt.dart';
import 'package:mesh/mesh.dart';
import 'package:toastification/toastification.dart';
import 'package:wave/wave.dart';

import '../data/levels.dart';
import '../engine/physics_engine.dart';
import '../l10n/l10n_ext.dart';
import '../models/game_models.dart';
import '../painters/bathroom_painter.dart';
import '../services/ad_service.dart';
import '../services/shader_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../widgets/how_to_play_sheet.dart';
import '../widgets/route_transitions.dart';
import '../widgets/supply_shop_dialog.dart';
import '../widgets/tactile_ui.dart';
import 'game_screen.dart';
import 'level_select_screen.dart';
import 'stats_settings_screen.dart';

/// Minimalist, uncluttered arcade home screen powered by real spring physics and live fluid preview.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.progress,
    required this.soundService,
    required this.onProgressChanged,
    required this.onResetStats,
    this.adService,
    this.shaderService,
    this.initialShortcut,
  });

  final PlayerProgress progress;
  final SoundService soundService;
  final AdService? adService;
  final ShaderService? shaderService;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final Future<void> Function() onResetStats;
  final String? initialShortcut;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final PhysicsEngine _previewEngine;
  late final Ticker _ticker;
  Duration? _lastTick;
  double _ambientTime = 0.0;
  bool _logoBounced = false;

  @override
  void initState() {
    super.initState();
    _previewEngine = PhysicsEngine(level: LevelCatalog.campaign.first);
    _previewEngine.setAim(angleDeg: 32, force: 0.49);
    _ticker = createTicker(_onTick)..start();
    if (widget.initialShortcut != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.initialShortcut == 'daily') {
          _openGame(GameMode.daily, 1);
        } else if (widget.initialShortcut == 'endless') {
          _openGame(GameMode.endless, 1);
        }
      });
    }
  }

  @override
  void dispose() {
    _previewEngine.dispose();
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final prev = _lastTick;
    _lastTick = elapsed;
    if (prev == null) return;
    final dt = (elapsed - prev).inMicroseconds / 1000000.0;
    _ambientTime += dt;
    if (!widget.progress.reducedMotion && mounted) {
      setState(() {});
    }
  }

  void _openGame(
    GameMode mode,
    int initialLevel, {
    bool startTour = false,
  }) {
    widget.soundService.playUiTap();
    Navigator.of(context).push(
      splashPageRoute<void>(
        GameScreen(
          mode: mode,
          initialLevelIndex: initialLevel,
          progress: widget.progress,
          soundService: widget.soundService,
          adService: widget.adService,
          shaderService: widget.shaderService,
          onProgressChanged: widget.onProgressChanged,
          startTour: startTour,
        ),
      ),
    );
  }

  void _openLevelSelect() {
    widget.soundService.playUiTap();
    Navigator.of(context).push(
      splashPageRoute<void>(
        LevelSelectScreen(
          progress: widget.progress,
          soundService: widget.soundService,
          adService: widget.adService,
          shaderService: widget.shaderService,
          onProgressChanged: widget.onProgressChanged,
        ),
      ),
    );
  }

  void _openStatsSettings() {
    widget.soundService.playUiTap();
    Navigator.of(context).push(
      splashPageRoute<void>(
        StatsSettingsScreen(
          progress: widget.progress,
          soundService: widget.soundService,
          onProgressChanged: widget.onProgressChanged,
          onResetStats: widget.onResetStats,
        ),
      ),
    );
  }

  void _openSupplyBag() {
    widget.soundService.playUiTap();
    var dialogProgress = widget.progress;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return SupplyShopDialog(
            progress: dialogProgress,
            onWatchRewardedCoins: widget.adService != null
                ? () async {
                    final ok = await widget.adService!.showRewardedAd();
                    if (!ok || !mounted) return;
                    widget.soundService.handleEngineEvent(EngineEvent.coinPickup);
                    final updated = dialogProgress.copyWith(
                      coins: dialogProgress.coins + 25,
                    );
                    widget.onProgressChanged(updated);
                    if (ctx.mounted) {
                      setDialogState(() => dialogProgress = updated);
                    }
                    if (!widget.soundService.testMode && mounted) {
                      final l10n = context.l10n;
                      toastification.show(
                        context: context,
                        type: ToastificationType.success,
                        style: ToastificationStyle.minimal,
                        title: Text(l10n.rewardCoins25Title),
                        description: Text(l10n.rewardCoins25Body),
                        autoCloseDuration: const Duration(seconds: 2),
                      );
                    }
                  }
                : null,
            onUnlockAdScratch: widget.adService != null
                ? () async {
                    final ok = await widget.adService!.showRewardedAd();
                    if (!ok || !mounted) return false;
                    widget.soundService.playUiTap();
                    return true;
                  }
                : null,
            onClaimScratchPrize: (prize) {
              final now = DateTime.now();
              final today = '${now.year}-${now.month}-${now.day}';
              final nextSupplies = {...dialogProgress.supplies};
              final supply = prize.bonusSupply;
              if (supply != null) {
                final cur = nextSupplies[supply] ?? 0;
                nextSupplies[supply] = (cur + 1).clamp(0, supply.maxStock);
              }
              widget.soundService.handleEngineEvent(EngineEvent.coinPickup);
              final updated = dialogProgress.copyWith(
                coins: dialogProgress.coins + prize.bonusCoins,
                supplies: nextSupplies,
                dailyScratchDate: today,
              );
              widget.onProgressChanged(updated);
              if (ctx.mounted) {
                setDialogState(() => dialogProgress = updated);
              }
              if (!widget.soundService.testMode && mounted) {
                final l10n = context.l10n;
                toastification.show(
                  context: context,
                  type: ToastificationType.success,
                  style: ToastificationStyle.minimal,
                  title: Text(l10n.scratchTicketScratched),
                  description: Text(switch (prize) {
                    ScratchPrizeKind.coins20 => l10n.scratchPrizeCoins20,
                    ScratchPrizeKind.coins35 => l10n.scratchPrizeCoins35,
                    ScratchPrizeKind.jackpotCoins50 =>
                      l10n.scratchPrizeJackpot50,
                    ScratchPrizeKind.extraTimePack => l10n.scratchPrizeExtraTime,
                    ScratchPrizeKind.steadyHandPack =>
                      l10n.scratchPrizeSteadyHand,
                    ScratchPrizeKind.reserveTankPack =>
                      l10n.scratchPrizeReserveTank,
                  }),
                  autoCloseDuration: const Duration(seconds: 2),
                );
              }
            },
            onProgressUpdated: (updated) {
              widget.soundService.playUiTap();
              widget.onProgressChanged(updated);
              setDialogState(() => dialogProgress = updated);
            },
            onPurchase: (kind) {
              final curStock = dialogProgress.stockOf(kind);
              if (dialogProgress.coins < kind.cost ||
                  curStock >= kind.maxStock) {
                return;
              }
              widget.soundService.playUiTap();
              final updated = dialogProgress.copyWith(
                coins: dialogProgress.coins - kind.cost,
                supplies: {
                  ...dialogProgress.supplies,
                  kind: curStock + 1,
                },
              );
              widget.onProgressChanged(updated);
              setDialogState(() => dialogProgress = updated);
            },
          );
        },
      ),
    );
  }

  void _openArcadeModes() {
    widget.soundService.playUiTap();
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final l10n = ctx.l10n;
        return Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.border, width: 1.5),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      l10n.arcadeModes,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded, color: AppColors.ink),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ModeSheetTile(
                      label: l10n.survival,
                      icon: Icons.favorite_rounded,
                      color: AppColors.coral,
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _openGame(GameMode.classicSurvival, 1);
                      },
                    ),
                    _ModeSheetTile(
                      label: l10n.stealth,
                      icon: Icons.bedtime_rounded,
                      color: AppColors.violet,
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _openGame(GameMode.stealth, 1);
                      },
                    ),
                    _ModeSheetTile(
                      label: l10n.blitz60s,
                      icon: Icons.flash_on_rounded,
                      color: AppColors.goldLip,
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _openGame(GameMode.blitz, 1);
                      },
                    ),
                    _ModeSheetTile(
                      label: l10n.party2p,
                      icon: Icons.group_rounded,
                      color: AppColors.azure,
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _openGame(GameMode.partyPass, 1);
                      },
                    ),
                    _ModeSheetTile(
                      label: l10n.bossRush,
                      icon: Icons.security_rounded,
                      color: AppColors.coral,
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _openGame(GameMode.bossRush, 1);
                      },
                    ),
                    _ModeSheetTile(
                      label: l10n.burst,
                      icon: Icons.bolt_rounded,
                      color: AppColors.azure,
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _openGame(GameMode.burstPuzzle, 1);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      },
    );
  }

  void _cycleTheme() {
    widget.soundService.playUiTap();
    final owned = BathroomTheme.values
        .where((t) => t.isStarterFree || widget.progress.unlockedThemes.contains(t))
        .toList();
    final curIdx = owned.indexOf(widget.progress.selectedTheme);
    final next = owned[(curIdx + 1) % owned.length];
    widget.onProgressChanged(
      widget.progress.copyWith(selectedTheme: next),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = RoomThemePalette.resolve(widget.progress.selectedTheme, 1);
    final l10n = context.l10n;
    final painterLabels = {
      'tapToLift': l10n.painterTapToLift,
      'bankMirror': l10n.painterBankMirror,
      'sleepZzz': l10n.painterSleepZzz,
      'sleepAlert': l10n.painterSleepAlert,
      'sleepHey': l10n.painterSleepHey,
    };

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: palette.isNight ? 0.14 : 0.28,
            child: CustomPaint(
              painter: BathroomPainter(
                engine: _previewEngine,
                palette: palette,
                ambientTime: _ambientTime,
                showTrajectoryHint: false,
                reducedMotion: widget.progress.reducedMotion,
                equippedHat: widget.progress.equippedHat,
                equippedPet: widget.progress.equippedPet,
                streamStyle: widget.progress.equippedStream,
                customStreamColor:
                    Color(widget.progress.customStreamColorValue),
                streamShader: widget.shaderService?.streamShader,
                rippleShader: widget.shaderService?.rippleShader,
                resolveCallout: l10n.callout,
                painterLabels: painterLabels,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.canvas.withValues(alpha: 0.96),
                  AppColors.canvas.withValues(alpha: 0.80),
                  AppColors.canvas.withValues(alpha: 0.94),
                ],
              ),
            ),
          ),
          IgnorePointer(
            child: Builder(
              builder: (context) {
                final scheme = Theme.of(context).colorScheme;
                final motion = widget.progress.reducedMotion ? 0.0 : 1.0;
                final driftX = math.sin(_ambientTime * 0.42) * 0.08 * motion;
                final driftY = math.cos(_ambientTime * 0.35) * 0.08 * motion;
                final base = AppColors.canvas.withValues(alpha: 0.25);
                final primaryTint = scheme.primary.withValues(
                  alpha: palette.isNight ? 0.14 : 0.09,
                );
                final secondaryTint = scheme.secondary.withValues(
                  alpha: palette.isNight ? 0.12 : 0.08,
                );
                final tertiaryTint = scheme.tertiary.withValues(
                  alpha: palette.isNight ? 0.10 : 0.07,
                );
                return OMeshGradient(
                  mesh: OMeshRect(
                    width: 3,
                    height: 3,
                    smoothColors: true,
                    vertices: [
                      OVertex(0.0, 0.0),
                      OVertex(0.5 + driftX, 0.0),
                      OVertex(1.0, 0.0),
                      OVertex(0.0, 0.5 - driftY),
                      OVertex(0.5 - driftX, 0.5 + driftY),
                      OVertex(1.0, 0.5 + driftY),
                      OVertex(0.0, 1.0),
                      OVertex(0.5 - driftX, 1.0),
                      OVertex(1.0, 1.0),
                    ],
                    colors: [
                      primaryTint,
                      base,
                      secondaryTint,
                      base,
                      tertiaryTint,
                      base,
                      secondaryTint,
                      base,
                      primaryTint,
                    ],
                  ),
                );
              },
            ),
          ),
          if (!widget.progress.reducedMotion)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 76,
              child: IgnorePointer(
                child: LayoutBuilder(
                  builder: (context, constraints) => WaveWidget(
                    config: CustomConfig(
                      colors: [
                        AppColors.azure.withValues(
                          alpha: palette.isNight ? 0.14 : 0.10,
                        ),
                        AppColors.mint.withValues(
                          alpha: palette.isNight ? 0.10 : 0.07,
                        ),
                      ],
                      durations: const [7500, 5200],
                      heightPercentages: const [0.35, 0.55],
                    ),
                    size: Size(constraints.maxWidth, 76),
                    waveAmplitude: 8,
                    waveFrequency: 1.5,
                  ),
                ),
              ),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: Column(
                children: [
                  _buildTopBar(),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 560;
                        return wide
                            ? _buildLandscapeHero()
                            : _buildPortraitHero();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    final l10n = context.l10n;
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    final dailyDone = widget.progress.dailyCompletedDate == today;

    return Row(
      children: [
        _CoinsPill(
          coins: widget.progress.coins,
          onTap: _openSupplyBag,
        ),
        const SizedBox(width: 8),
        _MinimalPill(
          icon: dailyDone ? Icons.check_circle_rounded : Icons.today_rounded,
          iconColor: dailyDone ? AppColors.mint : AppColors.goldLip,
          label: widget.progress.dailyStreakCount > 0
              ? l10n.dailyStreak(widget.progress.dailyStreakCount)
              : l10n.daily,
          onTap: () => _openGame(GameMode.daily, 1),
        ),
        const Spacer(),
        _MinimalIconBtn(
          icon: Icons.palette_outlined,
          tooltip: l10n.themeLabel(widget.progress.selectedTheme),
          onTap: _cycleTheme,
        ),
        const SizedBox(width: 8),
        _MinimalIconBtn(
          icon: Icons.help_outline_rounded,
          tooltip: l10n.guide,
          onTap: () {
            widget.soundService.playUiTap();
            showDialog<void>(
              context: context,
              builder: (ctx) => HowToPlayDialog(
                onStartTour: () {
                  Navigator.of(ctx).pop();
                  _openGame(GameMode.campaignSingle, 1, startTour: true);
                },
              ),
            );
          },
        ),
        const SizedBox(width: 8),
        _MinimalIconBtn(
          icon: Icons.tune_rounded,
          tooltip: l10n.settings,
          onTap: _openStatsSettings,
        ),
      ],
    );
  }

  Widget _buildInteractiveLogo() {
    final raw = Tilt.base(
      disable: widget.progress.reducedMotion,
      tiltConfig: const TiltConfig(
        angle: 9.0,
        enableGestureSensors: false,
      ),
      lightConfig: LightConfig(
        disable: widget.progress.reducedMotion,
        maxIntensity: 0.22,
      ),
      borderRadius: BorderRadius.circular(18),
      child: Image.asset(
        'assets/icon/app_icon.png',
        width: 66,
        height: 66,
        fit: BoxFit.cover,
      ),
    );

    final springLogo = GestureDetector(
      onTap: () {
        widget.soundService.playUiTap();
        setState(() => _logoBounced = !_logoBounced);
      },
      child: PhysicsBuilder(
        value: _logoBounced ? 1.0 : 0.0,
        lowerBound: -0.4,
        upperBound: 1.4,
        physics: Spring.playful,
        builder: (context, v, child) {
          final s = 1.0 + (v - (v > 0.5 ? 1.0 : 0.0)).abs() * 0.14;
          return Transform.scale(scale: s, child: child);
        },
        child: raw,
      ),
    );

    return widget.progress.reducedMotion
        ? springLogo
        : springLogo
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .moveY(begin: -3, end: 3, duration: 2200.ms, curve: Curves.easeInOut);
  }

  Widget _buildLandscapeHero() {
    final l10n = context.l10n;
    final currentStage =
        LevelCatalog.forCampaignIndex(widget.progress.highestUnlockedLevel);

    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildInteractiveLogo(),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.brandSplash,
                        style: const TextStyle(
                          fontSize: 42,
                          height: 0.95,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                          letterSpacing: -1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 16, color: AppColors.gold),
                          const SizedBox(width: 4),
                          AnimatedFlipCounter(
                            value: widget.progress.totalStars,
                            duration: const Duration(milliseconds: 420),
                            textStyle: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          )
              .animate()
              .fadeIn(duration: 280.ms)
              .slideX(begin: -0.04, end: 0, duration: 280.ms),
        ),
        const SizedBox(width: 24),
        Expanded(
          flex: 5,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 330),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TactileButton(
                    onPressed: _openLevelSelect,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    borderRadius: 18,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.play,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              Text(
                                l10n.stageLine(
                                  widget.progress.highestUnlockedLevel,
                                  l10n.levelTitle(currentStage.index),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.play_arrow_rounded, size: 28),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _MinimalModePill(
                          label: l10n.endless,
                          icon: Icons.all_inclusive_rounded,
                          color: AppColors.goldLip,
                          onTap: () => _openGame(GameMode.endless, 1),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MinimalModePill(
                          label: l10n.lab,
                          icon: Icons.science_rounded,
                          color: AppColors.mintLip,
                          onTap: () => _openGame(GameMode.sandbox, 1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _MinimalModePill(
                          label: l10n.duel2p,
                          icon: Icons.sports_kabaddi_rounded,
                          color: AppColors.violet,
                          onTap: () => _openGame(GameMode.splitDuel, 1),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MinimalModePill(
                          label: l10n.modes,
                          icon: Icons.grid_view_rounded,
                          color: AppColors.azure,
                          onTap: _openArcadeModes,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
              .animate()
              .fadeIn(delay: 80.ms, duration: 280.ms)
              .slideX(begin: 0.04, end: 0, duration: 280.ms),
        ),
      ],
    );
  }

  Widget _buildPortraitHero() {
    final l10n = context.l10n;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildInteractiveLogo(),
            const SizedBox(height: 10),
            Text(
              l10n.brandSplash,
              style: const TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: TactileButton(
                onPressed: _openLevelSelect,
                child: Center(
                  child: Text(
                    l10n.play,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MinimalModePill(
                    label: l10n.endless,
                    icon: Icons.all_inclusive_rounded,
                    color: AppColors.goldLip,
                    onTap: () => _openGame(GameMode.endless, 1),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MinimalModePill(
                    label: l10n.lab,
                    icon: Icons.science_rounded,
                    color: AppColors.mintLip,
                    onTap: () => _openGame(GameMode.sandbox, 1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _MinimalModePill(
                    label: l10n.duel2p,
                    icon: Icons.sports_kabaddi_rounded,
                    color: AppColors.violet,
                    onTap: () => _openGame(GameMode.splitDuel, 1),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MinimalModePill(
                    label: l10n.modes,
                    icon: Icons.grid_view_rounded,
                    color: AppColors.azure,
                    onTap: _openArcadeModes,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeSheetTile extends StatelessWidget {
  const _ModeSheetTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      child: _MinimalModePill(
        label: label,
        icon: icon,
        color: color,
        onTap: onTap,
      ),
    );
  }
}

class _CoinsPill extends StatelessWidget {
  const _CoinsPill({
    required this.coins,
    required this.onTap,
  });

  final int coins;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final coinsTemplate = l10n.coinsCount(0);
    final coinsBefore = coinsTemplate.split('0').first;
    final coinsAfter = coinsTemplate.split('0').last;

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: l10n.coinsCount(coins),
      child: Material(
        key: const ValueKey('home_coins_pill'),
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  size: 15,
                  color: AppColors.goldLip,
                ),
                const SizedBox(width: 5),
                if (coinsBefore.isNotEmpty)
                  Text(
                    coinsBefore,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                AnimatedFlipCounter(
                  value: coins,
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutCubic,
                  textStyle: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                if (coinsAfter.isNotEmpty)
                  Text(
                    coinsAfter,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MinimalPill extends StatelessWidget {
  const _MinimalPill({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: iconColor),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MinimalIconBtn extends StatelessWidget {
  const _MinimalIconBtn({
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
        color: AppColors.surface,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(icon, size: 17, color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}

class _MinimalModePill extends StatelessWidget {
  const _MinimalModePill({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 1.4),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
