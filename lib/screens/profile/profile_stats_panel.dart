import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/ui.dart';
import 'achievements_gallery.dart';
import 'chapter_accuracy_chart.dart';
import 'mastery_grid.dart';
import 'profile_header.dart';
import 'streak_heatmap.dart';

/// Scrollable Profile & Stats content.
class ProfileStatsPanel extends StatelessWidget {
  const ProfileStatsPanel({
    super.key,
    required this.progress,
    required this.onProgressChanged,
  });

  final PlayerProgress progress;
  final ValueChanged<PlayerProgress> onProgressChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;

    return ListView(
      padding: EdgeInsets.only(bottom: t.space4),
      children: [
        ProfileHeader(
          progress: progress,
          onProgressChanged: onProgressChanged,
        ),
        SizedBox(height: t.space3),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.profileRecords, style: t.label),
              SizedBox(height: t.space2),
              _RecordRow(
                label: l10n.statEndlessScore,
                value: '${progress.endlessBestScore}',
              ),
              _RecordRow(
                label: l10n.statEndlessStreak,
                value: l10n.statEndlessStreakValue(progress.endlessBestStreak),
              ),
              _RecordRow(
                label: l10n.statBlitzBest,
                value: l10n.statBlitzBestValue(progress.blitzBestCount),
              ),
              _RecordRow(
                label: l10n.statBossRush,
                value: l10n.statBossRushValue(progress.bossRushBest),
              ),
              _RecordRow(
                label: l10n.statDailyStreak,
                value: l10n.statDailyStreakValue(progress.dailyStreakCount),
              ),
              _RecordRow(
                label: l10n.statCoins,
                value: '${progress.coins}',
              ),
              _RecordRow(
                label: l10n.statHighestLevel,
                value: l10n.statHighestLevelValue(progress.highestUnlockedLevel),
              ),
              _RecordRow(
                label: l10n.statStickers,
                value: l10n.statStickersValue(
                  progress.earnedAchievements.length,
                  AchievementId.values.length,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: t.space3),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.profileAccuracy, style: t.label),
              SizedBox(height: t.space2),
              ChapterAccuracyChart(
                bestAccuracyByLevel: progress.bestAccuracyByLevel,
                reducedMotion: progress.reducedMotion,
              ),
            ],
          ),
        ),
        SizedBox(height: t.space3),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.profileMastery, style: t.label),
              SizedBox(height: t.space2),
              MasteryGrid(progress: progress),
            ],
          ),
        ),
        SizedBox(height: t.space3),
        GlassCard(child: StreakHeatmap(dailyHistory: progress.dailyHistory)),
        SizedBox(height: t.space3),
        AchievementsGallery(progress: progress),
      ],
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: EdgeInsets.only(bottom: t.space2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: t.caption.copyWith(color: t.inkSoft),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            value,
            style: t.label.copyWith(color: t.ink),
          ),
        ],
      ),
    );
  }
}
