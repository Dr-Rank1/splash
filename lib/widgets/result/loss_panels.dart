import 'package:flutter/material.dart';
import 'package:splash_arcade/l10n/app_localizations.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/ui.dart';
import 'ceremony_shell.dart';
import 'fail_tips.dart';

/// Lost-attempt panel: fail cause, tailored tip, hearts, big Retry.
class LostAttemptPanel extends StatelessWidget {
  const LostAttemptPanel({
    super.key,
    required this.failReason,
    required this.livesLeft,
    required this.onRetry,
    required this.onMenu,
    this.level,
    this.blitzCleared,
  });

  final FailReason failReason;
  final int livesLeft;
  final VoidCallback onRetry;
  final VoidCallback onMenu;
  final LevelConfig? level;
  final int? blitzCleared;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final tip = failTipFor(
      l10n: l10n,
      reason: failReason,
      level: level,
      blitzCleared: blitzCleared,
    );
    final heartSlots = livesLeft < 1 ? 1 : livesLeft;

    return CeremonyShell(
      glowColor: t.gold,
      child: Semantics(
        label: failCauseLabel(l10n, failReason),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning_amber_rounded, size: 40, color: t.gold),
            SizedBox(height: t.space2),
            SplashBadge(
              label: failCauseLabel(l10n, failReason),
              kind: SplashBadgeKind.legendary,
            ),
            SizedBox(height: t.space2),
            Text(
              _headline(l10n, failReason),
              textAlign: TextAlign.center,
              style: t.h2.copyWith(color: t.ink),
            ),
            SizedBox(height: t.space2),
            Text(
              tip,
              textAlign: TextAlign.center,
              style: t.body.copyWith(color: t.inkSoft),
            ),
            SizedBox(height: t.space3),
            Semantics(
              label: l10n.livesLeft(livesLeft),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  heartSlots,
                  (i) => Padding(
                    padding: EdgeInsets.symmetric(horizontal: t.space1),
                    child: Icon(
                      Icons.favorite_rounded,
                      color: i < livesLeft ? t.coral : t.line,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: t.space2),
            Text(
              l10n.livesLeft(livesLeft),
              style: t.caption.copyWith(color: t.inkSoft),
            ),
            SizedBox(height: t.space5),
            SplashButton(
              onPressed: onRetry,
              variant: SplashButtonVariant.primary,
              size: SplashButtonSize.l,
              expanded: true,
              child: Text(l10n.retryNow),
            ),
            SizedBox(height: t.space3),
            SplashButton(
              onPressed: onMenu,
              variant: SplashButtonVariant.secondary,
              expanded: true,
              child: Text(l10n.home),
            ),
          ],
        ),
      ),
    );
  }

  static String _headline(AppLocalizations l10n, FailReason r) => switch (r) {
        FailReason.patienceOut => l10n.failFocusLostTitle,
        FailReason.messOverflow => l10n.failTooMuchMessTitle,
        FailReason.bladderEmpty => l10n.failOutOfSteamTitle,
        FailReason.wokeSleeper => l10n.failWokeSleeperTitle,
        FailReason.blitzTimeUp => l10n.failClockExpiredTitle,
        FailReason.none => l10n.failOopsTitle,
      };
}

/// Game-over panel: Continue (Extra Chance / ad), Restart stage, Home.
class GameOverPanel extends StatelessWidget {
  const GameOverPanel({
    super.key,
    required this.failReason,
    required this.mode,
    required this.extraChanceStock,
    required this.coins,
    required this.onRetry,
    required this.onMenu,
    this.onUseExtraChance,
    this.onWatchAdContinue,
    this.blitzCleared,
    this.level,
  });

  final FailReason failReason;
  final GameMode mode;
  final int extraChanceStock;
  final int coins;
  final VoidCallback onRetry;
  final VoidCallback onMenu;
  final VoidCallback? onUseExtraChance;
  final Future<void> Function()? onWatchAdContinue;
  final int? blitzCleared;
  final LevelConfig? level;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final hasChanceToken = extraChanceStock > 0;
    final canSpendCoins = coins >= SupplyKind.extraChance.cost;
    final showContinue =
        onUseExtraChance != null && (hasChanceToken || canSpendCoins);
    final tip = failTipFor(
      l10n: l10n,
      reason: failReason,
      level: level,
      blitzCleared: blitzCleared,
    );

    return CeremonyShell(
      glowColor: t.coral,
      child: Semantics(
        label: failReason == FailReason.blitzTimeUp
            ? l10n.timesUp
            : l10n.runOver,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.heart_broken_rounded, size: 40, color: t.coral),
            SizedBox(height: t.space2),
            Text(
              failReason == FailReason.blitzTimeUp
                  ? l10n.timesUp
                  : l10n.runOver,
              style: t.h2.copyWith(color: t.coral),
            ),
            SizedBox(height: t.space2),
            Text(
              tip,
              textAlign: TextAlign.center,
              style: t.body.copyWith(color: t.inkSoft),
            ),
            SizedBox(height: t.space4),
            if (showContinue && mode != GameMode.blitz) ...[
              SplashButton(
                onPressed: onUseExtraChance,
                variant: SplashButtonVariant.primary,
                expanded: true,
                child: Text(
                  hasChanceToken
                      ? l10n.useExtraChanceBag(extraChanceStock)
                      : l10n.continueExtraLife(SupplyKind.extraChance.cost),
                ),
              ),
              SizedBox(height: t.space2),
            ],
            if (onWatchAdContinue != null && mode != GameMode.blitz) ...[
              SplashButton(
                onPressed: () => onWatchAdContinue?.call(),
                variant: SplashButtonVariant.secondary,
                icon: Icons.ondemand_video_rounded,
                expanded: true,
                child: Text(l10n.watchAdLife),
              ),
              SizedBox(height: t.space3),
            ],
            Row(
              children: [
                Expanded(
                  child: SplashButton(
                    onPressed: onMenu,
                    variant: SplashButtonVariant.secondary,
                    child: Text(l10n.home),
                  ),
                ),
                SizedBox(width: t.space3),
                Expanded(
                  flex: 2,
                  child: SplashButton(
                    onPressed: onRetry,
                    variant: SplashButtonVariant.danger,
                    child: Text(
                      mode == GameMode.classicSurvival
                          ? l10n.restartFromLevel1
                          : l10n.restartStage,
                    ),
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
