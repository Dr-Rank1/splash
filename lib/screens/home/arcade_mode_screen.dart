import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/components/glass_card.dart';
import '../../ui/components/splash_badge.dart';
import '../../ui/components/splash_bottom_sheet.dart';
import '../../ui/components/splash_button.dart';
import '../../ui/components/splash_icon_button.dart';
import '../../ui/tokens/splash_tokens.dart';

/// Full-screen arcade mode grid replacing the old dialog picker.
class ArcadeModeScreen extends StatelessWidget {
  const ArcadeModeScreen({
    super.key,
    required this.progress,
    required this.onSelect,
  });

  final PlayerProgress progress;
  final void Function(GameMode mode, {bool gauntletWeekly}) onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final modes = [
      _ArcadeEntry(
        mode: GameMode.classicSurvival,
        title: l10n.survival,
        rules: l10n.arcadeSurvivalRules,
        how: l10n.arcadeHowSurvival,
        difficulty: l10n.difficultyMedium,
        icon: Icons.favorite_rounded,
        accent: t.coral,
        best: null,
      ),
      _ArcadeEntry(
        mode: GameMode.stealth,
        title: l10n.stealth,
        rules: l10n.arcadeStealthRules,
        how: l10n.arcadeHowStealth,
        difficulty: l10n.difficultyHard,
        icon: Icons.bedtime_rounded,
        accent: t.violet,
        best: null,
      ),
      _ArcadeEntry(
        mode: GameMode.blitz,
        title: l10n.blitz60s,
        rules: l10n.arcadeBlitzRules,
        how: l10n.arcadeHowBlitz,
        difficulty: l10n.difficultyMedium,
        icon: Icons.flash_on_rounded,
        accent: t.goldDeep,
        best: progress.blitzBestCount > 0
            ? l10n.modeBestRecord('${progress.blitzBestCount}')
            : null,
      ),
      _ArcadeEntry(
        mode: GameMode.partyPass,
        title: l10n.party2p,
        rules: l10n.arcadePartyRules,
        how: l10n.arcadeHowParty,
        difficulty: l10n.difficultyParty,
        icon: Icons.group_rounded,
        accent: t.azure,
        best: null,
      ),
      _ArcadeEntry(
        mode: GameMode.bossRush,
        title: l10n.bossRush,
        rules: l10n.arcadeBossRushRules,
        how: l10n.arcadeHowBossRush,
        difficulty: l10n.difficultyHard,
        icon: Icons.security_rounded,
        accent: t.coral,
        best: progress.bossRushBest > 0
            ? l10n.modeBestRecord('${progress.bossRushBest}')
            : null,
      ),
      _ArcadeEntry(
        mode: GameMode.burstPuzzle,
        title: l10n.burst,
        rules: l10n.arcadeBurstRules,
        how: l10n.arcadeHowBurst,
        difficulty: l10n.difficultyHard,
        icon: Icons.bolt_rounded,
        accent: t.aqua,
        best: null,
      ),
      _ArcadeEntry(
        mode: GameMode.gauntlet,
        title: l10n.gauntlet,
        rules: l10n.arcadeGauntletRules,
        how: l10n.arcadeHowGauntlet,
        difficulty: l10n.difficultyHard,
        icon: Icons.castle_rounded,
        accent: t.goldDeep,
        best: progress.gauntletBestDepth > 0
            ? l10n.modeBestRecord('${progress.gauntletBestDepth}')
            : null,
      ),
      _ArcadeEntry(
        mode: GameMode.gauntlet,
        title: l10n.gauntletWeekly,
        rules: l10n.arcadeWeeklyGauntletRules,
        how: l10n.arcadeHowWeeklyGauntlet,
        difficulty: l10n.difficultyHard,
        icon: Icons.calendar_month_rounded,
        accent: t.violet,
        gauntletWeekly: true,
        best: progress.weeklyGauntletBestDepth > 0
            ? l10n.modeBestRecord('${progress.weeklyGauntletBestDepth}')
            : null,
      ),
    ];

    return Scaffold(
      backgroundColor: t.canvas,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(t.space4, t.space3, t.space4, t.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SplashIconButton(
                    icon: Icons.close_rounded,
                    tooltip: l10n.cancel,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  SizedBox(width: t.space2),
                  Text(l10n.arcadeModes, style: t.h2.copyWith(color: t.ink)),
                ],
              ),
              SizedBox(height: t.space3),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 640;
                    final cross = wide ? 3 : 2;
                    return GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cross,
                        mainAxisSpacing: t.space3,
                        crossAxisSpacing: t.space3,
                        childAspectRatio: wide ? 1.25 : 1.05,
                      ),
                      itemCount: modes.length,
                      itemBuilder: (context, i) {
                        final m = modes[i];
                        return _ArcadeCard(
                          entry: m,
                          onPlay: () {
                            Navigator.of(context).pop();
                            onSelect(
                              m.mode,
                              gauntletWeekly: m.gauntletWeekly,
                            );
                          },
                          onHow: () => _showHow(context, m),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showHow(BuildContext context, _ArcadeEntry entry) async {
    final l10n = context.l10n;
    await showSplashBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(entry.title, style: ctx.tokens.h2),
            SizedBox(height: ctx.tokens.space2),
            Text(entry.how, style: ctx.tokens.body),
            SizedBox(height: ctx.tokens.space4),
            SplashButton(
              expanded: true,
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.gotIt),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArcadeEntry {
  const _ArcadeEntry({
    required this.mode,
    required this.title,
    required this.rules,
    required this.how,
    required this.difficulty,
    required this.icon,
    required this.accent,
    required this.best,
    this.gauntletWeekly = false,
  });

  final GameMode mode;
  final String title;
  final String rules;
  final String how;
  final String difficulty;
  final IconData icon;
  final Color accent;
  final String? best;
  final bool gauntletWeekly;
}

class _ArcadeCard extends StatelessWidget {
  const _ArcadeCard({
    required this.entry,
    required this.onPlay,
    required this.onHow,
  });

  final _ArcadeEntry entry;
  final VoidCallback onPlay;
  final VoidCallback onHow;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: '${entry.title}. ${entry.rules}',
      child: GlassCard(
        onTap: onPlay,
        padding: EdgeInsets.all(t.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: entry.accent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(t.radiusSm),
                  ),
                  child: Icon(entry.icon, color: entry.accent, size: 20),
                ),
                const Spacer(),
                SplashBadge(label: entry.difficulty),
              ],
            ),
            SizedBox(height: t.space2),
            Text(
              entry.title,
              style: t.title.copyWith(color: t.ink),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: t.space1),
            Expanded(
              child: Text(
                entry.rules,
                style: t.caption.copyWith(color: t.inkSoft, height: 1.25),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Row(
              children: [
                if (entry.best != null)
                  Flexible(
                    child: Text(
                      entry.best!,
                      style: t.caption.copyWith(
                        color: t.azureDeep,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                else
                  const Spacer(),
                TextButton(
                  onPressed: onHow,
                  child: Text(l10n.howItWorks, style: t.caption),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
