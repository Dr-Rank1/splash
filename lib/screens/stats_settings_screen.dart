import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:flutter/foundation.dart';

import '../aim/aim_scheme.dart';
import '../l10n/l10n_ext.dart';
import '../models/game_models.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../widgets/aim_scheme_picker.dart';
import '../widgets/perf_overlay.dart';
import '../widgets/tactile_ui.dart';
import 'dev/design_gallery_screen.dart';

/// Bright white Trophy Case, Theme Picker, and Control Preferences screen.
class StatsSettingsScreen extends StatelessWidget {
  const StatsSettingsScreen({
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(
          context.l10n.statsSettingsTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 620;
            final statsCol = _buildStatsCard(context);
            final settingsCol = _buildSettingsCard(context);

            if (wide) {
              return Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: SingleChildScrollView(child: statsCol)),
                    const SizedBox(width: 14),
                    Expanded(child: SingleChildScrollView(child: settingsCol)),
                  ],
                ),
              );
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  statsCol,
                  const SizedBox(height: 14),
                  settingsCol,
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatsCard(BuildContext context) {
    final l10n = context.l10n;

    return CleanCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.statsSection,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
              color: AppColors.azure,
            ),
          ),
          const SizedBox(height: 12),
          _StatRow(
            icon: Icons.monetization_on_rounded,
            color: AppColors.goldLip,
            label: l10n.statCoins,
            value: '${progress.coins}',
          ),
          _StatRow(
            icon: Icons.star_rounded,
            color: AppColors.gold,
            label: l10n.statStars,
            value: '${progress.totalStars}',
          ),
          _StatRow(
            icon: Icons.flag_rounded,
            color: AppColors.azure,
            label: l10n.statHighestLevel,
            value: l10n.statHighestLevelValue(progress.highestUnlockedLevel),
          ),
          _StatRow(
            icon: Icons.water_drop_rounded,
            color: AppColors.mint,
            label: l10n.statFlushes,
            value: '${progress.totalFlushes}',
          ),
          _StatRow(
            icon: Icons.all_inclusive_rounded,
            color: AppColors.violet,
            label: l10n.statEndlessScore,
            value: '${progress.endlessBestScore}',
          ),
          _StatRow(
            icon: Icons.local_fire_department_rounded,
            color: AppColors.coral,
            label: l10n.statEndlessStreak,
            value: l10n.statEndlessStreakValue(progress.endlessBestStreak),
          ),
          _StatRow(
            icon: Icons.flash_on_rounded,
            color: AppColors.gold,
            label: l10n.statBlitzBest,
            value: l10n.statBlitzBestValue(progress.blitzBestCount),
          ),
          _StatRow(
            icon: Icons.local_fire_department_outlined,
            color: AppColors.coral,
            label: l10n.statDailyStreak,
            value: l10n.statDailyStreakValue(progress.dailyStreakCount),
          ),
          _StatRow(
            icon: Icons.security_rounded,
            color: AppColors.violet,
            label: l10n.statBossRush,
            value: l10n.statBossRushValue(progress.bossRushBest),
          ),
          _StatRow(
            icon: Icons.verified_rounded,
            color: AppColors.mintLip,
            label: l10n.statStickers,
            value: l10n.statStickersValue(
              progress.earnedAchievements.length,
              AchievementId.values.length,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.chapterAccuracy,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: AppColors.inkMuted,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 118,
            child: _ChapterAccuracyChart(
              bestAccuracyByLevel: progress.bestAccuracyByLevel,
            ),
          ),
          if (progress.hitsByTarget.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              l10n.targetMastery,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: AppColors.inkMuted,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: TargetKind.values
                  .where((k) => (progress.hitsByTarget[k.name] ?? 0) > 0)
                  .take(6)
                  .map(
                    (k) => Chip(
                      label: Text(
                        '${l10n.gaugeLabel(k)}: ${l10n.masteryRank(progress.masteryRankFor(k))}',
                        style: const TextStyle(
                            fontSize: 10, fontWeight: FontWeight.w800),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: TactileButton(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) {
                    final dlgL10n = ctx.l10n;
                    return AlertDialog(
                      backgroundColor: AppColors.surface,
                      title: Text(dlgL10n.resetCampaignTitle),
                      content: Text(dlgL10n.resetCampaignBody),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: Text(dlgL10n.cancel),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.coral,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: Text(dlgL10n.reset),
                        ),
                      ],
                    );
                  },
                );
                if (confirmed == true) {
                  await onResetStats();
                }
              },
              backgroundColor: AppColors.surfaceAlt,
              lipColor: AppColors.borderLip,
              foregroundColor: AppColors.coral,
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Center(child: Text(l10n.resetStats)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context) {
    final l10n = context.l10n;

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.controlsThemeSection,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
                color: AppColors.azure,
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.oneThumbAutoFlow),
              subtitle: Text(l10n.oneThumbAutoFlowSubtitle),
              value: progress.autoFlowOnAim,
              onChanged: (v) {
                soundService.playUiTap();
                onProgressChanged(progress.copyWith(autoFlowOnAim: v));
              },
            ),
            AimSchemePicker(
              value: progress.aimScheme,
              reducedMotion: progress.reducedMotion,
              onChanged: (scheme) {
                soundService.playUiTap();
                final legacy = legacyAimFlagsFor(scheme);
                onProgressChanged(
                  progress.copyWith(
                    aimScheme: scheme,
                    joystickAim: legacy.joystickAim,
                    touchAnywhereAim: legacy.touchAnywhereAim,
                  ),
                );
              },
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.aimSnap),
              subtitle: Text(l10n.aimSnapSubtitle),
              value: progress.aimSnap,
              onChanged: (v) {
                soundService.playUiTap();
                onProgressChanged(progress.copyWith(aimSnap: v));
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.aimSensitivity),
              subtitle: Text(progress.aimSensitivity.toStringAsFixed(2)),
            ),
            Slider(
              min: 0.5,
              max: 2.0,
              divisions: 15,
              value: progress.aimSensitivity.clamp(0.5, 2.0),
              onChanged: (v) =>
                  onProgressChanged(progress.copyWith(aimSensitivity: v)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.aimSmoothing),
            ),
            Slider(
              min: 0,
              max: 1,
              divisions: 20,
              value: progress.aimSmoothing.clamp(0.0, 1.0),
              onChanged: (v) =>
                  onProgressChanged(progress.copyWith(aimSmoothing: v)),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.tiltPhoneToAim),
              subtitle: Text(l10n.tiltPhoneToAimSubtitle),
              value: progress.tiltToAim,
              onChanged: (v) {
                soundService.playUiTap();
                onProgressChanged(progress.copyWith(tiltToAim: v));
              },
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.tapToToggleFlow),
              subtitle: Text(l10n.tapToToggleFlowSubtitle),
              value: progress.toggleFlowMode,
              onChanged: (v) {
                soundService.playUiTap();
                onProgressChanged(progress.copyWith(toggleFlowMode: v));
              },
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.trainingSightDots),
              subtitle: Text(l10n.trainingSightDotsSubtitle),
              value: progress.showTrajectoryHint,
              onChanged: (v) {
                soundService.playUiTap();
                onProgressChanged(progress.copyWith(showTrajectoryHint: v));
              },
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.assistMode),
              subtitle: Text(l10n.assistModeSubtitle),
              value: progress.assistMode,
              onChanged: (v) {
                soundService.playUiTap();
                onProgressChanged(progress.copyWith(assistMode: v));
              },
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.soundEffects),
              subtitle: Text(l10n.soundEffectsSubtitle),
              value: progress.sfxEnabled,
              onChanged: (v) {
                soundService.playUiTap();
                onProgressChanged(progress.copyWith(sfxEnabled: v));
              },
            ),
            Text(
              l10n.hapticIntensityTitle,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            Wrap(
              spacing: 8,
              children: HapticIntensity.values.map((h) {
                final label = switch (h) {
                  HapticIntensity.off => l10n.hapticOff,
                  HapticIntensity.low => l10n.hapticLow,
                  HapticIntensity.normal => l10n.hapticNormal,
                  HapticIntensity.strong => l10n.hapticStrong,
                };
                return ChoiceChip(
                  label: Text(label),
                  selected: progress.hapticIntensity == h,
                  onSelected: (_) {
                    soundService.playUiTap();
                    onProgressChanged(
                      progress.copyWith(
                        hapticIntensity: h,
                        hapticsEnabled: h.enabled,
                      ),
                    );
                  },
                );
              }).toList(),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.reducedMotion),
              subtitle: Text(l10n.reducedMotionSubtitle),
              value: progress.reducedMotion,
              onChanged: (v) {
                soundService.playUiTap();
                onProgressChanged(progress.copyWith(reducedMotion: v));
              },
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.leftHandedHud),
              subtitle: Text(l10n.leftHandedHudSubtitle),
              value: progress.leftHanded,
              onChanged: (v) {
                soundService.playUiTap();
                onProgressChanged(progress.copyWith(leftHanded: v));
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.hudScale),
              subtitle: Text(l10n.hudScaleSubtitle),
            ),
            Slider(
              min: 0.8,
              max: 1.3,
              divisions: 10,
              label: '${(progress.hudScale * 100).round()}%',
              value: progress.hudScale.clamp(0.8, 1.3),
              onChanged: (v) {
                onProgressChanged(progress.copyWith(hudScale: v));
              },
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.rememberLastAim),
              subtitle: Text(l10n.rememberLastAimSubtitle),
              value: progress.rememberLastAim,
              onChanged: (v) {
                soundService.playUiTap();
                onProgressChanged(progress.copyWith(rememberLastAim: v));
              },
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.slideFlowPressure),
              subtitle: Text(l10n.slideFlowPressureSubtitle),
              value: progress.pressureFlowEnabled,
              onChanged: (v) {
                soundService.playUiTap();
                onProgressChanged(progress.copyWith(pressureFlowEnabled: v));
              },
            ),
            Text(
              l10n.colorModeTitle,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            Wrap(
              spacing: 8,
              children: ColorMode.values.map((m) {
                final label = switch (m) {
                  ColorMode.normal => l10n.colorModeNormal,
                  ColorMode.deuteranopia => l10n.colorModeDeuteranopia,
                  ColorMode.protanopia => l10n.colorModeProtanopia,
                  ColorMode.tritanopia => l10n.colorModeTritanopia,
                };
                return ChoiceChip(
                  label: Text(label),
                  selected: progress.colorMode == m,
                  onSelected: (_) {
                    soundService.playUiTap();
                    onProgressChanged(progress.copyWith(colorMode: m));
                  },
                );
              }).toList(),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.highContrastHud),
              subtitle: Text(l10n.highContrastHudSubtitle),
              value: progress.highContrastHud,
              onChanged: (v) {
                soundService.playUiTap();
                onProgressChanged(progress.copyWith(highContrastHud: v));
              },
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.realClockSky),
              subtitle: Text(l10n.realClockSkySubtitle),
              value: progress.realClockSky,
              onChanged: (v) {
                soundService.playUiTap();
                onProgressChanged(progress.copyWith(realClockSky: v));
              },
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.allowPortrait),
              subtitle: Text(l10n.allowPortraitSubtitle),
              value: progress.allowPortrait,
              onChanged: (v) {
                soundService.playUiTap();
                onProgressChanged(progress.copyWith(allowPortrait: v));
              },
            ),
            const SizedBox(height: 8),
            Text(
              l10n.appTheme,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: AppUiThemeMode.values.map((m) {
                final selected = progress.uiThemeMode == m;
                return ChoiceChip(
                  label: Text(context.l10n.uiThemeLabel(m)),
                  selected: selected,
                  onSelected: (_) {
                    soundService.playUiTap();
                    onProgressChanged(progress.copyWith(uiThemeMode: m));
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Text(
              context.l10n.language,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                _LanguageChip(
                  label: context.l10n.languageSystem,
                  selected: progress.localeCode == null,
                  onSelected: () {
                    soundService.playUiTap();
                    onProgressChanged(
                      progress.copyWith(localeCode: null),
                    );
                  },
                ),
                _LanguageChip(
                  label: context.l10n.languageEnglish,
                  selected: progress.localeCode == 'en',
                  onSelected: () {
                    soundService.playUiTap();
                    onProgressChanged(
                      progress.copyWith(localeCode: 'en'),
                    );
                  },
                ),
                _LanguageChip(
                  label: context.l10n.languageKiswahili,
                  selected: progress.localeCode == 'sw',
                  onSelected: () {
                    soundService.playUiTap();
                    onProgressChanged(
                      progress.copyWith(localeCode: 'sw'),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.graphicsQuality,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: GraphicsQuality.values.map((q) {
                final selected = progress.graphicsQuality == q;
                return ChoiceChip(
                  label: Text(l10n.graphicsLabel(q)),
                  selected: selected,
                  onSelected: (_) {
                    soundService.playUiTap();
                    onProgressChanged(progress.copyWith(graphicsQuality: q));
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            _VersionTapRow(soundService: soundService),
          ],
        ),
      ),
    );
  }
}

/// App version row; five taps toggles [PerfDebugGate] for the FPS overlay.
class _VersionTapRow extends StatefulWidget {
  const _VersionTapRow({required this.soundService});
  final SoundService soundService;

  @override
  State<_VersionTapRow> createState() => _VersionTapRowState();
}

class _VersionTapRowState extends State<_VersionTapRow> {
  int _taps = 0;
  DateTime? _lastTap;

  static const String _version = '1.1.0+2';

  void _onTap() {
    final now = DateTime.now();
    if (_lastTap == null || now.difference(_lastTap!) > const Duration(seconds: 2)) {
      _taps = 0;
    }
    _lastTap = now;
    _taps++;
    if (_taps >= 5) {
      _taps = 0;
      widget.soundService.playUiTap();
      // Broadcast via inherited-less toast; GameScreen also listens kDebugMode.
      // Store a session hint on the static so GameScreen can pick it up.
      PerfDebugGate.enabled = !PerfDebugGate.enabled;
      final l10n = context.l10n;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            PerfDebugGate.enabled
                ? l10n.perfOverlayUnlocked
                : l10n.perfOverlayLocked,
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _openGallery() {
    if (!kDebugMode) return;
    widget.soundService.playUiTap();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const DesignGalleryScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final versionLabel = context.l10n.versionLabel(_version);

    return Semantics(
      button: true,
      label: versionLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,
        onLongPress: kDebugMode ? _openGallery : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            versionLabel,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}


class _ChapterAccuracyChart extends StatelessWidget {
  const _ChapterAccuracyChart({required this.bestAccuracyByLevel});

  final Map<int, double> bestAccuracyByLevel;

  static const List<Color> _chapterColors = [
    AppColors.azure,
    AppColors.mint,
    AppColors.coral,
    AppColors.violet,
    AppColors.goldLip,
    AppColors.azureLip,
  ];

  @override
  Widget build(BuildContext context) {
    final groups = List.generate(6, (ch) {
      var sum = 0.0;
      var count = 0;
      for (var offset = 1; offset <= 6; offset++) {
        final acc = bestAccuracyByLevel[ch * 6 + offset];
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
            width: 15,
            color: _chapterColors[ch % _chapterColors.length],
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: 100,
              color: AppColors.surfaceAlt,
            ),
          ),
        ],
      );
    });

    return BarChart(
      BarChartData(
        minY: 0,
        maxY: 100,
        barGroups: groups,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 50,
          getDrawingHorizontalLine: (_) => const FlLine(
            color: AppColors.border,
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
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkMuted,
                  ),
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
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.inkSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.ink,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final l10n = context.l10n;
              return BarTooltipItem(
                '${l10n.chapterTitle(group.x)}: ${rod.toY.round()}%',
                const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.inkSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
