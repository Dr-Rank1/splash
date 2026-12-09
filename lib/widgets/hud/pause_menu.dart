import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/components/splash_button.dart';
import '../../ui/components/splash_dialog.dart';
import '../../ui/tokens/splash_tokens.dart';
import '../how_to_play_sheet.dart';

/// Pause content shown inside [GameOverlayModal] / SplashDialog shell.
class PauseMenuBody extends StatelessWidget {
  const PauseMenuBody({
    super.key,
    required this.progress,
    required this.level,
    required this.onProgressChanged,
    required this.onResume,
    required this.onRestart,
    required this.onQuit,
    this.onStartTour,
  });

  final PlayerProgress progress;
  final LevelConfig level;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onQuit;
  final VoidCallback? onStartTour;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final bestStars = progress.starsByLevel[level.index] ?? 0;
    final bestAcc = progress.bestAccuracyByLevel[level.index];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.levelTitle(level.index),
          style: t.h2.copyWith(color: t.ink),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: t.space1),
        Text(
          bestAcc == null
              ? l10n.pauseBestStars(bestStars)
              : l10n.pauseBestStats(
                  bestStars,
                  (bestAcc * 100).round(),
                ),
          style: t.caption.copyWith(color: t.inkSoft),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: t.space4),
        SplashButton(
          onPressed: onResume,
          child: Text(l10n.resume),
        ),
        SizedBox(height: t.space2),
        SplashButton(
          variant: SplashButtonVariant.secondary,
          onPressed: onRestart,
          child: Text(l10n.restart),
        ),
        SizedBox(height: t.space3),
        Text(l10n.quickToggles, style: t.label),
        Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(l10n.soundEffects, style: t.caption),
                value: progress.sfxEnabled,
                onChanged: (v) =>
                    onProgressChanged(progress.copyWith(sfxEnabled: v)),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(l10n.hapticFeedback, style: t.caption),
                value: progress.hapticsEnabled,
                onChanged: (v) =>
                    onProgressChanged(progress.copyWith(hapticsEnabled: v)),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(l10n.trainingSightDots, style: t.caption),
                value: progress.showTrajectoryHint,
                onChanged: (v) => onProgressChanged(
                  progress.copyWith(showTrajectoryHint: v),
                ),
              ),
              SizedBox(height: t.space2),
              Text(l10n.graphicsQuality, style: t.label),
              Wrap(
                spacing: t.space2,
                children: GraphicsQuality.values.map((q) {
                  final selected = progress.graphicsQuality == q;
                  return ChoiceChip(
                    label: Text(l10n.graphicsLabel(q)),
                    selected: selected,
                    onSelected: (_) => onProgressChanged(
                      progress.copyWith(graphicsQuality: q),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        SizedBox(height: t.space3),
        SplashButton(
          variant: SplashButtonVariant.ghost,
          onPressed: () {
            showDialog<void>(
              context: context,
              builder: (_) => HowToPlayDialog(onStartTour: onStartTour),
            );
          },
          child: Text(l10n.howToPlay),
        ),
        SizedBox(height: t.space2),
        SplashButton(
          variant: SplashButtonVariant.danger,
          onPressed: onQuit,
          child: Text(l10n.quitToMenu),
        ),
      ],
    );
  }
}

/// Convenience wrapper matching SplashDialog chrome for standalone use.
Future<void> showPauseSplashDialog({
  required BuildContext context,
  required PlayerProgress progress,
  required LevelConfig level,
  required ValueChanged<PlayerProgress> onProgressChanged,
  required VoidCallback onResume,
  required VoidCallback onRestart,
  required VoidCallback onQuit,
  VoidCallback? onStartTour,
}) {
  final l10n = context.l10n;
  return showSplashDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => SplashDialog(
      title: l10n.gamePaused,
      onClose: onResume,
      child: PauseMenuBody(
        progress: progress,
        level: level,
        onProgressChanged: onProgressChanged,
        onResume: () {
          Navigator.of(ctx).pop();
          onResume();
        },
        onRestart: () {
          Navigator.of(ctx).pop();
          onRestart();
        },
        onQuit: () {
          Navigator.of(ctx).pop();
          onQuit();
        },
        onStartTour: onStartTour,
      ),
    ),
  );
}
