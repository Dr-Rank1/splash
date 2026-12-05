import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../data/levels.dart';
import '../engine/physics_engine.dart';
import '../models/game_models.dart';
import '../painters/bathroom_painter.dart';
import '../services/ad_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../widgets/how_to_play_sheet.dart';
import '../widgets/route_transitions.dart';
import '../widgets/supply_shop_dialog.dart';
import '../widgets/tactile_ui.dart';
import 'game_screen.dart';
import 'level_select_screen.dart';
import 'stats_settings_screen.dart';

/// Ultra-minimal, airy white home screen with floating animated logo and quick mode pills.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.progress,
    required this.soundService,
    required this.onProgressChanged,
    required this.onResetStats,
    this.adService,
    this.initialShortcut,
  });

  final PlayerProgress progress;
  final SoundService soundService;
  final AdService? adService;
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

  void _openGame(GameMode mode, int initialLevel) {
    widget.soundService.playUiTap();
    Navigator.of(context).push(
      splashPageRoute<void>(
        GameScreen(
          mode: mode,
          initialLevelIndex: initialLevel,
          progress: widget.progress,
          soundService: widget.soundService,
          adService: widget.adService,
          onProgressChanged: widget.onProgressChanged,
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
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return SupplyShopDialog(
            progress: widget.progress,
            onWatchRewardedCoins: widget.adService != null
                ? () async {
                    final ok = await widget.adService!.showRewardedAd();
                    if (!ok || !mounted) return;
                    widget.soundService.handleEngineEvent(EngineEvent.coinPickup);
                    final updated = widget.progress.copyWith(
                      coins: widget.progress.coins + 25,
                    );
                    widget.onProgressChanged(updated);
                    if (ctx.mounted) {
                      Navigator.of(ctx).pop();
                      _openSupplyBag();
                    }
                  }
                : null,
            onProgressUpdated: (updated) {
              widget.soundService.playUiTap();
              widget.onProgressChanged(updated);
              Navigator.of(ctx).pop();
              _openSupplyBag();
            },
            onPurchase: (kind) {
              final curStock = widget.progress.stockOf(kind);
              if (widget.progress.coins < kind.cost ||
                  curStock >= kind.maxStock) {
                return;
              }
              widget.soundService.playUiTap();
              final updated = widget.progress.copyWith(
                coins: widget.progress.coins - kind.cost,
                supplies: {
                  ...widget.progress.supplies,
                  kind: curStock + 1,
                },
              );
              widget.onProgressChanged(updated);
              Navigator.of(ctx).pop();
              _openSupplyBag();
            },
          );
        },
      ),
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
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    final dailyDone = widget.progress.dailyCompletedDate == today;

    return Row(
      children: [
        _MinimalPill(
          icon: Icons.monetization_on_rounded,
          iconColor: AppColors.goldLip,
          label: '${widget.progress.coins} Coins',
          onTap: _openSupplyBag,
        ),
        const SizedBox(width: 8),
        _MinimalPill(
          icon: Icons.palette_outlined,
          iconColor: AppColors.azure,
          label: widget.progress.selectedTheme.label,
          onTap: _cycleTheme,
        ),
        const SizedBox(width: 8),
        _MinimalPill(
          icon: dailyDone ? Icons.check_circle_rounded : Icons.today_rounded,
          iconColor: dailyDone ? AppColors.mint : AppColors.goldLip,
          label: widget.progress.dailyStreakCount > 0
              ? 'Daily • ${widget.progress.dailyStreakCount}d'
              : (dailyDone ? 'Daily ✓' : 'Daily'),
          onTap: () => _openGame(GameMode.daily, 1),
        ),
        const Spacer(),
        _MinimalIconBtn(
          icon: Icons.help_outline_rounded,
          tooltip: 'Guide',
          onTap: () {
            widget.soundService.playUiTap();
            showDialog<void>(
              context: context,
              builder: (_) => const HowToPlayDialog(),
            );
          },
        ),
        const SizedBox(width: 8),
        _MinimalIconBtn(
          icon: Icons.tune_rounded,
          tooltip: 'Settings',
          onTap: _openStatsSettings,
        ),
      ],
    );
  }

  Widget _buildLandscapeHero() {
    final logo = ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Image.asset(
        'assets/icon/app_icon.png',
        width: 64,
        height: 64,
        fit: BoxFit.cover,
      ),
    );

    final animatedLogo = widget.progress.reducedMotion
        ? logo
        : logo
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .moveY(begin: -3, end: 3, duration: 2200.ms, curve: Curves.easeInOut);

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
                  animatedLogo,
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SPLASH!',
                        style: TextStyle(
                          fontSize: 40,
                          height: 0.95,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                          letterSpacing: -1.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.progress.totalStars}/${LevelCatalog.maxStars} ★  •  36 Worlds',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkSecondary,
                        ),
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
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TactileButton(
                    onPressed: _openLevelSelect,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    borderRadius: 18,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '24-LEVEL CAMPAIGN',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                'Lv.${widget.progress.highestUnlockedLevel} • +12 Trick, Gadgets & Bosses',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.play_arrow_rounded, size: 24),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _MinimalModePill(
                          label: 'Survival',
                          icon: Icons.favorite_rounded,
                          color: AppColors.coral,
                          onTap: () => _openGame(GameMode.classicSurvival, 1),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _MinimalModePill(
                          label: 'Endless',
                          icon: Icons.all_inclusive_rounded,
                          color: AppColors.goldLip,
                          onTap: () => _openGame(GameMode.endless, 1),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _MinimalModePill(
                          label: 'Lab',
                          icon: Icons.science_rounded,
                          color: AppColors.mintLip,
                          onTap: () => _openGame(GameMode.sandbox, 1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _MinimalModePill(
                          label: 'Stealth',
                          icon: Icons.bedtime_rounded,
                          color: AppColors.violet,
                          onTap: () => _openGame(GameMode.stealth, 1),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _MinimalModePill(
                          label: '60s Blitz',
                          icon: Icons.flash_on_rounded,
                          color: AppColors.goldLip,
                          onTap: () => _openGame(GameMode.blitz, 1),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _MinimalModePill(
                          label: '2P Party',
                          icon: Icons.group_rounded,
                          color: AppColors.azure,
                          onTap: () => _openGame(GameMode.partyPass, 1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _MinimalModePill(
                          label: 'Boss Rush',
                          icon: Icons.security_rounded,
                          color: AppColors.coral,
                          onTap: () => _openGame(GameMode.bossRush, 1),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _MinimalModePill(
                          label: 'Burst',
                          icon: Icons.bolt_rounded,
                          color: AppColors.azure,
                          onTap: () => _openGame(GameMode.burstPuzzle, 1),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _MinimalModePill(
                          label: '2P Duel',
                          icon: Icons.sports_kabaddi_rounded,
                          color: AppColors.violet,
                          onTap: () => _openGame(GameMode.splitDuel, 1),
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
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              'assets/icon/app_icon.png',
              width: 68,
              height: 68,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'SPLASH!',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: TactileButton(
              onPressed: _openLevelSelect,
              child: const Center(child: Text('24-LEVEL CAMPAIGN')),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MinimalModePill(
                  label: 'Survival',
                  icon: Icons.favorite_rounded,
                  color: AppColors.coral,
                  onTap: () => _openGame(GameMode.classicSurvival, 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MinimalModePill(
                  label: 'Endless',
                  icon: Icons.all_inclusive_rounded,
                  color: AppColors.goldLip,
                  onTap: () => _openGame(GameMode.endless, 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MinimalModePill(
                  label: 'Lab',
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
                  label: 'Stealth',
                  icon: Icons.bedtime_rounded,
                  color: AppColors.violet,
                  onTap: () => _openGame(GameMode.stealth, 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MinimalModePill(
                  label: '60s Blitz',
                  icon: Icons.flash_on_rounded,
                  color: AppColors.goldLip,
                  onTap: () => _openGame(GameMode.blitz, 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MinimalModePill(
                  label: '2P Party',
                  icon: Icons.group_rounded,
                  color: AppColors.azure,
                  onTap: () => _openGame(GameMode.partyPass, 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _MinimalModePill(
                  label: 'Boss Rush',
                  icon: Icons.security_rounded,
                  color: AppColors.coral,
                  onTap: () => _openGame(GameMode.bossRush, 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MinimalModePill(
                  label: 'Burst',
                  icon: Icons.bolt_rounded,
                  color: AppColors.azure,
                  onTap: () => _openGame(GameMode.burstPuzzle, 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MinimalModePill(
                  label: '2P Duel',
                  icon: Icons.sports_kabaddi_rounded,
                  color: AppColors.violet,
                  onTap: () => _openGame(GameMode.splitDuel, 1),
                ),
              ),
            ],
          ),
        ],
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
          padding: const EdgeInsets.symmetric(vertical: 8.5, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 1.4),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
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
