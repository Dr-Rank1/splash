import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../data/levels.dart';
import '../engine/physics_engine.dart';
import '../models/game_models.dart';
import '../painters/bathroom_painter.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../widgets/how_to_play_sheet.dart';
import '../widgets/tactile_ui.dart';
import 'game_screen.dart';
import 'level_select_screen.dart';
import 'stats_settings_screen.dart';

/// Bright daylight porcelain home screen with live theme selector & game modes.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.progress,
    required this.soundService,
    required this.onProgressChanged,
    required this.onResetStats,
  });

  final PlayerProgress progress;
  final SoundService soundService;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final Future<void> Function() onResetStats;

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
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          mode: mode,
          initialLevelIndex: initialLevel,
          progress: widget.progress,
          soundService: widget.soundService,
          onProgressChanged: widget.onProgressChanged,
        ),
      ),
    );
  }

  void _openLevelSelect() {
    widget.soundService.playUiTap();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LevelSelectScreen(
          progress: widget.progress,
          soundService: widget.soundService,
          onProgressChanged: widget.onProgressChanged,
        ),
      ),
    );
  }

  void _openStatsSettings() {
    widget.soundService.playUiTap();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StatsSettingsScreen(
          progress: widget.progress,
          soundService: widget.soundService,
          onProgressChanged: widget.onProgressChanged,
          onResetStats: widget.onResetStats,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = RoomThemePalette.resolve(
      widget.progress.selectedTheme,
      1,
    );

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Live animated bathroom preview
          Opacity(
            opacity: palette.isNight ? 0.25 : 0.42,
            child: CustomPaint(
              painter: BathroomPainter(
                engine: _previewEngine,
                palette: palette,
                ambientTime: _ambientTime,
                showTrajectoryHint: false,
                reducedMotion: widget.progress.reducedMotion,
              ),
            ),
          ),
          // Soft bright white atmospheric wash
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  AppColors.canvas.withValues(alpha: 0.92),
                  AppColors.canvas.withValues(alpha: 0.72),
                  AppColors.canvas.withValues(alpha: 0.88),
                ],
              ),
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 600;
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                  child: wide ? _buildLandscapeLayout() : _buildCompactLayout(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLandscapeLayout() {
    return Row(
      children: [
        // Left: Crisp logo, title, theme selector strip, stats & actions
        Expanded(
          flex: 5,
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          'assets/icon/app_icon.png',
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SPLASH!',
                            style: TextStyle(
                              fontSize: 32,
                              height: 1.0,
                              fontWeight: FontWeight.w900,
                              color: AppColors.ink,
                              letterSpacing: -0.6,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Physics Target Arcade',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.azureLip,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Aim your stream through shifting gravity, fan drafts, rolling bowls, bank mirrors & swinging curtains.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _ThemeChipBar(
                    selected: widget.progress.selectedTheme,
                    onSelected: (theme) {
                      widget.soundService.playUiTap();
                      widget.onProgressChanged(
                        widget.progress.copyWith(selectedTheme: theme),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _StatChip(
                        icon: Icons.star_rounded,
                        color: AppColors.gold,
                        label:
                            '${widget.progress.totalStars} / ${LevelCatalog.maxStars} Stars',
                      ),
                      _StatChip(
                        icon: Icons.bolt_rounded,
                        color: AppColors.azure,
                        label:
                            'Endless: ${widget.progress.endlessBestScore}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      TactileButton(
                        onPressed: () {
                          widget.soundService.playUiTap();
                          showDialog<void>(
                            context: context,
                            builder: (_) => const HowToPlayDialog(),
                          );
                        },
                        backgroundColor: AppColors.surface,
                        lipColor: AppColors.borderLip,
                        foregroundColor: AppColors.ink,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 8,
                        ),
                        lipHeight: 3,
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.help_outline_rounded, size: 16),
                            SizedBox(width: 5),
                            Text('Guide', style: TextStyle(fontSize: 12.5)),
                          ],
                        ),
                      ),
                      TactileButton(
                        onPressed: _openStatsSettings,
                        backgroundColor: AppColors.surface,
                        lipColor: AppColors.borderLip,
                        foregroundColor: AppColors.ink,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 8,
                        ),
                        lipHeight: 3,
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.tune_rounded, size: 16),
                            SizedBox(width: 5),
                            Text('Settings', style: TextStyle(fontSize: 12.5)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 22),
        // Right: Tactile white mode cards
        Expanded(
          flex: 5,
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ModeCard(
                    title: '16-LEVEL CAMPAIGN',
                    subtitle:
                        'Level ${widget.progress.highestUnlockedLevel} • 4 Themed Worlds',
                    icon: Icons.map_rounded,
                    accent: AppColors.azure,
                    primary: true,
                    onTap: _openLevelSelect,
                  ),
                  const SizedBox(height: 9),
                  _ModeCard(
                    title: 'SURVIVAL RUN',
                    subtitle: '3 lives from Level 1 to 16—arcade challenge',
                    icon: Icons.favorite_rounded,
                    accent: AppColors.coral,
                    onTap: () => _openGame(GameMode.classicSurvival, 1),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Expanded(
                        child: _ModeCard(
                          title: 'ENDLESS',
                          subtitle: 'Procedural rounds',
                          icon: Icons.all_inclusive_rounded,
                          accent: AppColors.gold,
                          compact: true,
                          onTap: () => _openGame(GameMode.endless, 1),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: _ModeCard(
                          title: 'PHYSICS LAB',
                          subtitle: 'Custom sandbox',
                          icon: Icons.science_rounded,
                          accent: AppColors.mint,
                          compact: true,
                          onTap: () => _openGame(GameMode.sandbox, 1),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactLayout() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          const Text(
            'SPLASH!',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          _ThemeChipBar(
            selected: widget.progress.selectedTheme,
            onSelected: (theme) {
              widget.soundService.playUiTap();
              widget.onProgressChanged(
                widget.progress.copyWith(selectedTheme: theme),
              );
            },
          ),
          const SizedBox(height: 12),
          _ModeCard(
            title: '16-LEVEL CAMPAIGN',
            subtitle: 'Level ${widget.progress.highestUnlockedLevel} unlocked',
            icon: Icons.map_rounded,
            accent: AppColors.azure,
            primary: true,
            onTap: _openLevelSelect,
          ),
          const SizedBox(height: 8),
          _ModeCard(
            title: 'SURVIVAL RUN',
            subtitle: '3 lives • Level 1 to 16',
            icon: Icons.favorite_rounded,
            accent: AppColors.coral,
            onTap: () => _openGame(GameMode.classicSurvival, 1),
          ),
          const SizedBox(height: 8),
          _ModeCard(
            title: 'ENDLESS',
            subtitle: 'Best Score: ${widget.progress.endlessBestScore}',
            icon: Icons.all_inclusive_rounded,
            accent: AppColors.gold,
            onTap: () => _openGame(GameMode.endless, 1),
          ),
          const SizedBox(height: 8),
          _ModeCard(
            title: 'PHYSICS LAB',
            subtitle: 'Custom sliders',
            icon: Icons.science_rounded,
            accent: AppColors.mint,
            onTap: () => _openGame(GameMode.sandbox, 1),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    showDialog<void>(
                      context: context,
                      builder: (_) => const HowToPlayDialog(),
                    );
                  },
                  child: const Text('Guide'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: _openStatsSettings,
                  child: const Text('Settings'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemeChipBar extends StatelessWidget {
  const _ThemeChipBar({
    required this.selected,
    required this.onSelected,
  });

  final BathroomTheme selected;
  final ValueChanged<BathroomTheme> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: BathroomTheme.values.map((t) {
        final active = t == selected;
        return GestureDetector(
          onTap: () => onSelected(t),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: active ? AppColors.ink : AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: active ? AppColors.ink : AppColors.border,
                width: 1.4,
              ),
            ),
            child: Text(
              t.label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: active ? Colors.white : AppColors.inkSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border, width: 1.4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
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
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.onTap,
    this.primary = false,
    this.compact = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;
  final bool primary;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      onTap: onTap,
      padding: EdgeInsets.all(compact ? 11 : 13),
      backgroundColor: primary ? AppColors.azure : AppColors.surface,
      borderColor: primary ? AppColors.azureLip : AppColors.border,
      lipHeight: primary ? 4 : 3,
      child: Row(
        children: [
          Container(
            width: compact ? 34 : 40,
            height: compact ? 34 : 40,
            decoration: BoxDecoration(
              color: primary ? Colors.white.withValues(alpha: 0.22) : accent,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: compact ? 18 : 22,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 12.5 : 14.5,
                    fontWeight: FontWeight.w900,
                    color: primary ? Colors.white : AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 10.5 : 12,
                    fontWeight: FontWeight.w600,
                    color: primary
                        ? Colors.white.withValues(alpha: 0.90)
                        : AppColors.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (!compact)
            Icon(
              Icons.chevron_right_rounded,
              color: primary ? Colors.white : AppColors.inkMuted,
            ),
        ],
      ),
    );
  }
}
