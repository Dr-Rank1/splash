import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../challenge/challenge_codec.dart';
import '../l10n/l10n_ext.dart';
import '../models/game_models.dart';
import '../ui/ui.dart';
import 'hud/pause_menu.dart';
import 'result/bonus_wheel_prize.dart';
import 'result/loss_panels.dart';
import 'result/party_pass_card.dart';
import 'result/win_ceremony.dart';

export 'result/bonus_wheel_prize.dart';

/// Victory ceremony, attempt-failed, game-over, and pause modal overlay.
class GameOverlayModal extends StatefulWidget {
  const GameOverlayModal({
    super.key,
    required this.phase,
    required this.failReason,
    required this.result,
    required this.livesLeft,
    required this.mode,
    required this.hasNextLevel,
    required this.extraChanceStock,
    required this.coins,
    required this.reducedMotion,
    required this.onResume,
    required this.onRetry,
    required this.onNext,
    required this.onMenu,
    this.onUseExtraChance,
    this.onWatchAdContinue,
    this.waitingPartyPassMessage,
    this.onStartPartyTurn2,
    this.onClaimMopBonus,
    this.onClaimBonusWheelPrize,
    this.onUnlockBonusWheelAd,
    this.onDoubleCoinsAd,
    this.onStarPop,
    this.progress,
    this.level,
    this.onProgressChanged,
    this.onStartTour,
    this.isNewBestAccuracy = false,
    this.isNewBestStars = false,
    this.unlockedChapterIndex,
    this.xpBefore = 0,
    this.xpGained = 0,
    this.challengeInviteBuilder,
    this.timeAttackMedal = 0,
  });

  final GamePhase phase;
  final FailReason failReason;
  final LevelResult? result;
  final int livesLeft;
  final GameMode mode;
  final bool hasNextLevel;
  final int extraChanceStock;
  final int coins;
  final bool reducedMotion;
  final VoidCallback onResume;
  final VoidCallback onRetry;
  final VoidCallback onNext;
  final VoidCallback onMenu;
  final VoidCallback? onUseExtraChance;
  final Future<void> Function()? onWatchAdContinue;
  final String? waitingPartyPassMessage;
  final VoidCallback? onStartPartyTurn2;
  final VoidCallback? onClaimMopBonus;
  final ValueChanged<BonusWheelPrize>? onClaimBonusWheelPrize;
  final Future<bool> Function()? onUnlockBonusWheelAd;
  final Future<bool> Function()? onDoubleCoinsAd;
  final ValueChanged<int>? onStarPop;
  final PlayerProgress? progress;
  final LevelConfig? level;
  final ValueChanged<PlayerProgress>? onProgressChanged;
  final VoidCallback? onStartTour;
  final bool isNewBestAccuracy;
  final bool isNewBestStars;
  final int? unlockedChapterIndex;
  final int xpBefore;
  final int xpGained;
  final ChallengeInvite Function()? challengeInviteBuilder;
  final int timeAttackMedal;

  @override
  State<GameOverlayModal> createState() => _GameOverlayModalState();
}

class _GameOverlayModalState extends State<GameOverlayModal> {
  late final ConfettiController _confetti;

  bool get _shouldConfetti {
    final res = widget.result;
    if (widget.phase != GamePhase.won ||
        widget.waitingPartyPassMessage != null ||
        widget.reducedMotion ||
        res == null) {
      return false;
    }
    return res.stars >= 2 || widget.isNewBestAccuracy || widget.isNewBestStars;
  }

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(milliseconds: 1400));
    if (_shouldConfetti) {
      _confetti.play();
    }
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final body = widget.waitingPartyPassMessage != null
        ? _buildPartyPassPrompt()
        : switch (widget.phase) {
            GamePhase.paused => _buildPaused(),
            GamePhase.won => WinCeremonyPanel(
                result: widget.result!,
                mode: widget.mode,
                hasNextLevel: widget.hasNextLevel,
                coins: widget.coins,
                reducedMotion: widget.reducedMotion,
                onRetry: widget.onRetry,
                onNext: widget.onNext,
                onMenu: widget.onMenu,
                onClaimMopBonus: widget.onClaimMopBonus,
                onClaimBonusWheelPrize: widget.onClaimBonusWheelPrize,
                onUnlockBonusWheelAd: widget.onUnlockBonusWheelAd,
                onDoubleCoinsAd: widget.onDoubleCoinsAd,
                onStarPop: widget.onStarPop,
                isNewBestAccuracy: widget.isNewBestAccuracy,
                isNewBestStars: widget.isNewBestStars,
                unlockedChapterIndex: widget.unlockedChapterIndex,
                level: widget.level,
                xpBefore: widget.xpBefore,
                xpGained: widget.xpGained,
                challengeInviteBuilder: widget.challengeInviteBuilder,
                timeAttackMedal: widget.timeAttackMedal,
              ),
            GamePhase.lostAttempt => LostAttemptPanel(
                failReason: widget.failReason,
                livesLeft: widget.livesLeft,
                onRetry: widget.onRetry,
                onMenu: widget.onMenu,
                level: widget.level,
                blitzCleared: widget.result?.blitzCleared,
              ),
            GamePhase.gameOver => GameOverPanel(
                failReason: widget.failReason,
                mode: widget.mode,
                extraChanceStock: widget.extraChanceStock,
                coins: widget.coins,
                onRetry: widget.onRetry,
                onMenu: widget.onMenu,
                onUseExtraChance: widget.onUseExtraChance,
                onWatchAdContinue: widget.onWatchAdContinue,
                blitzCleared: widget.result?.blitzCleared,
                level: widget.level,
              ),
            GamePhase.playing => const SizedBox.shrink(),
          };

    final card = Material(
      type: MaterialType.transparency,
      child: body,
    );

    return ColoredBox(
      color: t.ink.withValues(alpha: 0.45),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_shouldConfetti)
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confetti,
                blastDirectionality: BlastDirectionality.explosive,
                numberOfParticles: 24,
                colors: [t.azure, t.gold, t.mint, t.coral],
              ),
            ),
          Center(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: (widget.reducedMotion ||
                        widget.phase == GamePhase.lostAttempt)
                    ? card
                    : card
                        .animate()
                        .scale(
                          begin: const Offset(0.92, 0.92),
                          end: const Offset(1.0, 1.0),
                          duration: 220.ms,
                          curve: Curves.easeOutBack,
                        )
                        .fadeIn(duration: 160.ms),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartyPassPrompt() {
    final l10n = context.l10n;
    return CeremonyPartyCard(
      title: l10n.passPhoneP2,
      message: widget.waitingPartyPassMessage!,
      actionLabel: l10n.startP2Turn,
      onAction: widget.onStartPartyTurn2,
    );
  }

  Widget _buildPaused() {
    final l10n = context.l10n;
    final progress = widget.progress;
    final level = widget.level;
    if (progress != null &&
        level != null &&
        widget.onProgressChanged != null) {
      return PauseMenuBody(
        progress: progress,
        level: level,
        onProgressChanged: (next) {
          widget.onProgressChanged!(next);
          setState(() {});
        },
        onResume: widget.onResume,
        onRestart: widget.onRetry,
        onQuit: widget.onMenu,
        onStartTour: widget.onStartTour,
      );
    }
    final t = context.tokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.pause_circle_filled_rounded, size: 40, color: t.azure),
        SizedBox(height: t.space2),
        Text(l10n.gamePaused, style: t.h2.copyWith(color: t.ink)),
        SizedBox(height: t.space4),
        Row(
          children: [
            Expanded(
              child: SplashButton(
                onPressed: widget.onMenu,
                variant: SplashButtonVariant.secondary,
                child: Text(l10n.menu),
              ),
            ),
            SizedBox(width: t.space2),
            Expanded(
              child: SplashButton(
                onPressed: widget.onRetry,
                variant: SplashButtonVariant.primary,
                child: Text(l10n.restart),
              ),
            ),
            SizedBox(width: t.space2),
            Expanded(
              child: SplashButton(
                onPressed: widget.onResume,
                child: Text(l10n.resume),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
