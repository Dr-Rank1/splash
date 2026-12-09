import 'package:flutter/material.dart';

import '../../gauntlet/gauntlet_run.dart';
import '../../l10n/l10n_ext.dart';
import '../../ui/components/glass_card.dart';
import '../../ui/components/splash_button.dart';
import '../../ui/tokens/splash_tokens.dart';

/// End-of-run summary: depth, score, perks, best, coins.
class GauntletSummary extends StatelessWidget {
  const GauntletSummary({
    super.key,
    required this.run,
    required this.bestDepth,
    required this.isNewBest,
    required this.onDone,
    required this.onRetry,
  });

  final GauntletRun run;
  final int bestDepth;
  final bool isNewBest;
  final VoidCallback onDone;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Material(
      color: t.ink.withValues(alpha: 0.55),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: EdgeInsets.all(t.space4),
              child: GlassCard(
                opaque: true,
                padding: EdgeInsets.all(t.space4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      run.clearedAll
                          ? l10n.gauntletVictoryTitle
                          : l10n.gauntletDefeatTitle,
                      style: t.h2.copyWith(color: t.ink),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: t.space3),
                    _stat(t, l10n.gauntletDepthLabel, '${run.clearedRounds}/${run.maxRounds}'),
                    _stat(t, l10n.gauntletScoreLabel, '${run.score}'),
                    _stat(t, l10n.gauntletCoinsLabel, '+${run.coinsEarned}'),
                    _stat(
                      t,
                      run.weekly
                          ? l10n.gauntletWeeklyBestLabel
                          : l10n.gauntletBestLabel,
                      '$bestDepth${isNewBest ? ' ★' : ''}',
                    ),
                    if (run.perks.isNotEmpty) ...[
                      SizedBox(height: t.space3),
                      Text(l10n.gauntletPerksUsed, style: t.title.copyWith(color: t.ink)),
                      SizedBox(height: t.space2),
                      Wrap(
                        spacing: t.space2,
                        runSpacing: t.space2,
                        children: [
                          for (final p in run.perks)
                            Chip(
                              avatar: Icon(l10n.perkIcon(p), size: 16),
                              label: Text(l10n.perkTitle(p), style: t.caption),
                              backgroundColor: t.glass,
                              side: BorderSide(color: t.glassBorder),
                            ),
                        ],
                      ),
                    ],
                    SizedBox(height: t.space4),
                    SplashButton(
                      expanded: true,
                      onPressed: onRetry,
                      child: Text(l10n.gauntletRetry),
                    ),
                    SizedBox(height: t.space2),
                    SplashButton(
                      expanded: true,
                      variant: SplashButtonVariant.secondary,
                      onPressed: onDone,
                      child: Text(l10n.home),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(SplashTokens t, String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: t.space1),
      child: Row(
        children: [
          Expanded(child: Text(label, style: t.body.copyWith(color: t.inkSoft))),
          Text(value, style: t.title.copyWith(color: t.ink)),
        ],
      ),
    );
  }
}
