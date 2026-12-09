import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';
import 'package:flutter_tilt/flutter_tilt.dart';

import 'package:splash_arcade/l10n/app_localizations.dart';

import '../data/levels.dart';
import '../l10n/l10n_ext.dart';
import '../models/game_models.dart';
import '../services/share_service.dart';
import '../theme/app_theme.dart';
import 'hud/pause_menu.dart';
import 'tactile_ui.dart';

enum BonusWheelPrize {
  coins15('coins_15', coins: 15),
  coins30('coins_30', coins: 30),
  coins50('coins_50', coins: 50),
  extraTime('extra_time', coins: 5, supply: SupplyKind.extraTime),
  steadyHand('steady_hand', coins: 5, supply: SupplyKind.steadyHand),
  reserveTank('reserve_tank', coins: 5, supply: SupplyKind.reserveTank);

  const BonusWheelPrize(this.id, {required this.coins, this.supply});

  final String id;
  final int coins;
  final SupplyKind? supply;
}

String localizedBonusWheelPrize(BonusWheelPrize prize, AppLocalizations l10n) =>
    switch (prize) {
      BonusWheelPrize.coins15 => l10n.wheelPrizeCoins15,
      BonusWheelPrize.coins30 => l10n.wheelPrizeCoins30,
      BonusWheelPrize.coins50 => l10n.wheelPrizeCoins50Jackpot,
      BonusWheelPrize.extraTime => l10n.wheelPrizeExtraTime,
      BonusWheelPrize.steadyHand => l10n.wheelPrizeSteadyHand,
      BonusWheelPrize.reserveTank => l10n.wheelPrizeReserveTank,
    };

/// Minimal clean Victory (with confetti, Breakdown Strip, Stickers, Quick Mop, Postcard Share & Replay Scrubber),
/// Attempt Failed, Game Over, and Pause modal overlay.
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
    this.progress,
    this.level,
    this.onProgressChanged,
    this.onStartTour,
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
  final PlayerProgress? progress;
  final LevelConfig? level;
  final ValueChanged<PlayerProgress>? onProgressChanged;
  final VoidCallback? onStartTour;

  @override
  State<GameOverlayModal> createState() => _GameOverlayModalState();
}

class _GameOverlayModalState extends State<GameOverlayModal> {
  late final ConfettiController _confetti;
  final GlobalKey _postcardKey = GlobalKey();
  bool _showReplay = false;
  int _replayIndex = 0;
  double _mopProgress = 0.0;
  bool _mopClaimed = false;
  bool _wheelClaimed = false;

  Future<void> _openBonusWheel({required bool freeSpin}) async {
    if (_wheelClaimed || widget.onClaimBonusWheelPrize == null) return;
    if (!freeSpin) {
      if (widget.onUnlockBonusWheelAd == null) return;
      final ok = await widget.onUnlockBonusWheelAd!.call();
      if (!ok || !mounted) return;
    }
    final prize = await showDialog<BonusWheelPrize>(
      context: context,
      builder: (_) => const _BonusWheelDialog(),
    );
    if (prize == null || !mounted) return;
    setState(() => _wheelClaimed = true);
    widget.onClaimBonusWheelPrize!(prize);
  }

  Future<void> _sharePostcard(LevelResult res) async {
    final l10n = context.l10n;
    final pct = (res.accuracy * 100).round();
    try {
      final boundary =
          _postcardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final img = await boundary.toImage(pixelRatio: 2.0);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      if (data != null) {
        await ShareService.sharePng(
          data.buffer.asUint8List(),
          l10n.shareClearedLevel(res.levelIndex, pct),
        );
      }
    } catch (_) {
      await ShareService.shareText(
        l10n.shareClearedLevelFallback(res.levelIndex, pct),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(milliseconds: 1400));
    if (widget.phase == GamePhase.won && !widget.reducedMotion) {
      _confetti.play();
    }
    final frames = widget.result?.replayFrames ?? const [];
    if (frames.isNotEmpty) {
      _replayIndex = frames.length - 1;
    }
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final card = Container(
      margin: const EdgeInsets.all(14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: const [
          BoxShadow(color: AppColors.borderLip, offset: Offset(0, 5)),
        ],
      ),
      child: widget.waitingPartyPassMessage != null
          ? _buildPartyPassPrompt()
          : switch (widget.phase) {
              GamePhase.paused => _buildPaused(),
              GamePhase.won => _buildWon(),
              GamePhase.lostAttempt => _buildLostAttempt(),
              GamePhase.gameOver => _buildGameOver(),
              GamePhase.playing => const SizedBox.shrink(),
            },
    );

    return ColoredBox(
      color: AppColors.ink.withValues(alpha: 0.45),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.phase == GamePhase.won &&
              widget.waitingPartyPassMessage == null &&
              !widget.reducedMotion)
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confetti,
                blastDirectionality: BlastDirectionality.explosive,
                numberOfParticles: 24,
                colors: const [
                  AppColors.azure,
                  AppColors.gold,
                  AppColors.mint,
                  AppColors.coral,
                ],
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.group_rounded, size: 40, color: AppColors.violet),
        const SizedBox(height: 6),
        Text(
          l10n.passPhoneP2,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          widget.waitingPartyPassMessage!,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.inkSecondary, fontSize: 13),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: TactileButton(
            onPressed: widget.onStartPartyTurn2,
            backgroundColor: AppColors.violet,
            lipColor: AppColors.violetLip,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(child: Text(l10n.startP2Turn)),
          ),
        ),
      ],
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.pause_circle_filled_rounded,
            size: 40, color: AppColors.azure),
        const SizedBox(height: 6),
        Text(
          l10n.gamePaused,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TactileButton(
                onPressed: widget.onMenu,
                backgroundColor: AppColors.surfaceAlt,
                lipColor: AppColors.borderLip,
                foregroundColor: AppColors.ink,
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Center(child: Text(l10n.menu)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TactileButton(
                onPressed: widget.onRetry,
                backgroundColor: AppColors.gold,
                lipColor: AppColors.goldLip,
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Center(child: Text(l10n.restart)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TactileButton(
                onPressed: widget.onResume,
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Center(child: Text(l10n.resume)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWon() {
    final l10n = context.l10n;
    final res = widget.result!;
    final isFinale = widget.mode == GameMode.campaignSingle &&
        res.levelIndex >= LevelCatalog.allCampaignAndPuzzles.length;
    final hasReplay = res.replayFrames.length >= 2;
    final headline = switch (widget.mode) {
      GameMode.partyPass || GameMode.splitDuel =>
        res.partySummary ?? l10n.win2pMatchComplete,
      GameMode.blitz => l10n.winBlitzComplete(res.blitzCleared),
      GameMode.daily => l10n.winDailyCleared,
      GameMode.stealth => l10n.winStealthClear,
      GameMode.burstPuzzle => l10n.winBurstComplete,
      GameMode.bossRush => l10n.winBossDefeated,
      GameMode.endless => l10n.winCleanSplash,
      _ => isFinale
          ? l10n.winAllStagesMastered
          : l10n.winStageClear(res.levelIndex),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tilt.base(
          disable: widget.reducedMotion,
          borderRadius: BorderRadius.circular(18),
          tiltConfig: const TiltConfig(
            angle: 7.0,
            enableGestureSensors: false,
          ),
          lightConfig: LightConfig(
            disable: widget.reducedMotion,
            maxIntensity: 0.16,
          ),
          child: RepaintBoundary(
            key: _postcardKey,
            child: Container(
              color: AppColors.surface,
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isFinale ||
                      widget.mode == GameMode.partyPass ||
                      widget.mode == GameMode.splitDuel) ...[
                    const Icon(Icons.emoji_events_rounded,
                        size: 38, color: AppColors.gold),
                    const SizedBox(height: 4),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      final earned = i < res.stars;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          earned
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 34,
                          color: earned ? AppColors.gold : AppColors.borderLip,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    headline,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: AppColors.mintLip,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _AnimatedStatPill(
                        label: l10n.accuracy,
                        value: (res.accuracy * 100).round(),
                        suffix: '%',
                        color: AppColors.azure,
                      ),
                      _AnimatedStatPill(
                        label: l10n.bullseye,
                        value: (res.bullseyeRatio * 100).round(),
                        suffix: '%',
                        color: AppColors.gold,
                      ),
                      _AnimatedStatPill(
                        label: l10n.coins,
                        value: res.coinsEarned,
                        prefix: '+',
                        color: AppColors.goldLip,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.hitBreakdown(
                      res.bullseyeHits,
                      res.normalHits,
                      res.rimHits,
                      res.messHits,
                    ),
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (res.messHits >= 8 && !_mopClaimed && widget.onClaimMopBonus != null) ...[
          const SizedBox(height: 8),
          GestureDetector(
            onHorizontalDragUpdate: (d) {
              setState(() {
                _mopProgress =
                    (_mopProgress + d.delta.dx.abs() / 130.0).clamp(0.0, 1.0);
                if (_mopProgress >= 1.0 && !_mopClaimed) {
                  _mopClaimed = true;
                  widget.onClaimMopBonus?.call();
                }
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.azure),
              ),
              child: Column(
                children: [
                  Text(
                    l10n.mopHint((_mopProgress * 100).round()),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.azureLip,
                    ),
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: _mopProgress,
                    backgroundColor: Colors.white,
                    valueColor: const AlwaysStoppedAnimation(AppColors.mint),
                  ),
                ],
              ),
            ),
          ),
        ] else if (_mopClaimed) ...[
          const SizedBox(height: 6),
          Text(
            l10n.floorCleanBonus,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.mintLip,
            ),
          ),
        ],
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 4,
          children: [
            if (hasReplay)
              TextButton.icon(
                onPressed: () => setState(() => _showReplay = !_showReplay),
                icon: Icon(
                  _showReplay ? Icons.expand_less : Icons.play_arrow_rounded,
                  size: 16,
                ),
                label: Text(
                  _showReplay ? l10n.hideReplay : l10n.replay,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                ),
              ),
            TextButton.icon(
              onPressed: () => _sharePostcard(res),
              icon: const Icon(Icons.ios_share_rounded, size: 15),
              label: Text(
                l10n.sharePostcard,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
            ),
            if (!_wheelClaimed && widget.onClaimBonusWheelPrize != null) ...[
              if (res.stars >= 3 ||
                  widget.mode == GameMode.daily ||
                  widget.mode == GameMode.bossRush)
                TextButton.icon(
                  onPressed: () => _openBonusWheel(freeSpin: true),
                  icon: const Icon(Icons.casino_rounded,
                      size: 15, color: AppColors.goldLip),
                  label: Text(
                    l10n.luckySpin,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      color: AppColors.goldLip,
                    ),
                  ),
                )
              else if (widget.onUnlockBonusWheelAd != null)
                TextButton.icon(
                  onPressed: () => _openBonusWheel(freeSpin: false),
                  icon: const Icon(Icons.ondemand_video_rounded,
                      size: 15, color: AppColors.azure),
                  label: Text(
                    l10n.adSpin,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.azure,
                    ),
                  ),
                ),
            ],
          ],
        ),
        if (res.newlyUnlockedAchievements.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: res.newlyUnlockedAchievements
                .map(
                  (a) => Chip(
                    avatar: const Icon(Icons.verified_rounded,
                        size: 14, color: AppColors.mint),
                    label: Text(
                      l10n.achievementChipCoins(
                        l10n.achievementTitle(a),
                        a.rewardCoins,
                      ),
                      style: const TextStyle(
                          fontSize: 10.5, fontWeight: FontWeight.w800),
                    ),
                    backgroundColor: AppColors.mint.withValues(alpha: 0.12),
                    visualDensity: VisualDensity.compact,
                  ),
                )
                .toList(),
          ),
        ],
        if (hasReplay && _showReplay) ...[
          const SizedBox(height: 6),
          Container(
            height: 92,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: CustomPaint(
              painter: _MiniReplayPainter(
                frame: res.replayFrames[
                    _replayIndex.clamp(0, res.replayFrames.length - 1)],
              ),
            ),
          ),
          Slider(
            value: _replayIndex
                .toDouble()
                .clamp(0, (res.replayFrames.length - 1).toDouble()),
            min: 0,
            max: (res.replayFrames.length - 1).toDouble(),
            onChanged: (v) => setState(() => _replayIndex = v.round()),
          ),
        ],
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: TactileButton(
                onPressed: widget.onMenu,
                backgroundColor: AppColors.surfaceAlt,
                lipColor: AppColors.borderLip,
                foregroundColor: AppColors.ink,
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Center(child: Text(l10n.menu)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TactileButton(
                onPressed: widget.onRetry,
                backgroundColor: AppColors.surfaceAlt,
                lipColor: AppColors.borderLip,
                foregroundColor: AppColors.ink,
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Center(child: Text(l10n.replay)),
              ),
            ),
            if (widget.hasNextLevel) ...[
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: TactileButton(
                  onPressed: widget.onNext,
                  backgroundColor: AppColors.mint,
                  lipColor: AppColors.mintLip,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Center(child: Text(l10n.nextLevel)),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildLostAttempt() {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.warning_rounded, size: 36, color: AppColors.gold),
        const SizedBox(height: 6),
        Text(
          _failHeadline(l10n, widget.failReason),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${_failBody(l10n, widget.failReason)} (${l10n.livesLeft(widget.livesLeft)})',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AppColors.inkSecondary),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: TactileButton(
            onPressed: widget.onRetry,
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Text(
                l10n.retryNow,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        TactileButton(
          onPressed: widget.onMenu,
          backgroundColor: AppColors.surfaceAlt,
          lipColor: AppColors.borderLip,
          foregroundColor: AppColors.ink,
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Center(child: Text(l10n.menu)),
        ),
      ],
    );
  }

  Widget _buildGameOver() {
    final l10n = context.l10n;
    final hasChanceToken = widget.extraChanceStock > 0;
    final canSpendCoins = widget.coins >= SupplyKind.extraChance.cost;
    final showContinueOption =
        widget.onUseExtraChance != null && (hasChanceToken || canSpendCoins);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.heart_broken_rounded,
            size: 38, color: AppColors.coral),
        const SizedBox(height: 6),
        Text(
          widget.failReason == FailReason.blitzTimeUp
              ? l10n.timesUp
              : l10n.runOver,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: AppColors.coral,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _failBody(l10n, widget.failReason),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AppColors.inkSecondary),
        ),
        const SizedBox(height: 16),
        if (showContinueOption && widget.mode != GameMode.blitz) ...[
          SizedBox(
            width: double.infinity,
            child: TactileButton(
              onPressed: widget.onUseExtraChance,
              backgroundColor: AppColors.mint,
              lipColor: AppColors.mintLip,
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: Text(
                  hasChanceToken
                      ? l10n.useExtraChanceBag(widget.extraChanceStock)
                      : l10n.continueExtraLife(SupplyKind.extraChance.cost),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (widget.onWatchAdContinue != null && widget.mode != GameMode.blitz) ...[
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => widget.onWatchAdContinue?.call(),
              icon: const Icon(Icons.ondemand_video_rounded, size: 17),
              label: Text(l10n.watchAdLife),
            ),
          ),
          const SizedBox(height: 10),
        ],
        Row(
          children: [
            Expanded(
              child: TactileButton(
                onPressed: widget.onMenu,
                backgroundColor: AppColors.surfaceAlt,
                lipColor: AppColors.borderLip,
                foregroundColor: AppColors.ink,
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Center(child: Text(l10n.mainMenu)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: TactileButton(
                onPressed: widget.onRetry,
                backgroundColor: AppColors.coral,
                lipColor: AppColors.coralLip,
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Center(
                  child: Text(
                    widget.mode == GameMode.classicSurvival
                        ? l10n.restartFromLevel1
                        : l10n.newRun,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _failHeadline(AppLocalizations l10n, FailReason r) {
    return switch (r) {
      FailReason.patienceOut => l10n.failFocusLostTitle,
      FailReason.messOverflow => l10n.failTooMuchMessTitle,
      FailReason.bladderEmpty => l10n.failOutOfSteamTitle,
      FailReason.wokeSleeper => l10n.failWokeSleeperTitle,
      FailReason.blitzTimeUp => l10n.failClockExpiredTitle,
      FailReason.none => l10n.failOopsTitle,
    };
  }

  String _failBody(AppLocalizations l10n, FailReason r) {
    return switch (r) {
      FailReason.patienceOut => l10n.failFocusLostBody,
      FailReason.messOverflow => l10n.failTooMuchMessBody,
      FailReason.bladderEmpty => l10n.failOutOfSteamBody,
      FailReason.wokeSleeper => l10n.failWokeSleeperBody,
      FailReason.blitzTimeUp => widget.result != null
          ? l10n.failClockExpiredBodyBlitz(widget.result!.blitzCleared)
          : l10n.failClockExpiredBodyGeneric,
      FailReason.none => l10n.failOopsBody,
    };
  }
}

class _MiniReplayPainter extends CustomPainter {
  _MiniReplayPainter({required this.frame});

  final ReplayFrame frame;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 1000.0;
    final sy = size.height / 560.0;
    canvas.save();
    canvas.scale(sx, sy);

    // Horizon floor line
    canvas.drawLine(
      const Offset(0, 470),
      const Offset(1000, 470),
      Paint()
        ..color = AppColors.borderLip
        ..strokeWidth = 6,
    );
    // Character marker
    canvas.drawCircle(const Offset(148, 410), 22, Paint()..color = AppColors.azure);
    // Target silhouette
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(690, 390, 90, 80),
        const Radius.circular(14),
      ),
      Paint()..color = AppColors.mint.withValues(alpha: 0.45),
    );
    // Replay droplets
    final dropPaint = Paint()..color = AppColors.gold;
    for (final pt in frame.particles) {
      canvas.drawCircle(pt, 9, dropPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MiniReplayPainter old) => true;
}

class _AnimatedStatPill extends StatelessWidget {
  const _AnimatedStatPill({
    required this.label,
    required this.value,
    required this.color,
    this.prefix,
    this.suffix,
  });

  final String label;
  final int value;
  final Color color;
  final String? prefix;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: AppColors.inkSecondary,
            ),
          ),
          const SizedBox(height: 2),
          AnimatedFlipCounter(
            value: value,
            prefix: prefix,
            suffix: suffix,
            duration: const Duration(milliseconds: 520),
            curve: Curves.easeOutCubic,
            textStyle: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _BonusWheelDialog extends StatefulWidget {
  const _BonusWheelDialog();

  @override
  State<_BonusWheelDialog> createState() => _BonusWheelDialogState();
}

class _BonusWheelDialogState extends State<_BonusWheelDialog> {
  final StreamController<int> _selected = StreamController<int>.broadcast();
  final int _rolledIndex =
      math.Random().nextInt(BonusWheelPrize.values.length);
  bool _spinning = false;
  bool _finished = false;

  static const List<Color> _sliceColors = [
    AppColors.azure,
    AppColors.mint,
    AppColors.goldLip,
    AppColors.coral,
    AppColors.violet,
    AppColors.azureLip,
  ];

  @override
  void dispose() {
    _selected.close();
    super.dispose();
  }

  void _spinNow() {
    if (_spinning || _finished) return;
    setState(() => _spinning = true);
    _selected.add(_rolledIndex);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prize = BonusWheelPrize.values[_rolledIndex];
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.bonusPrizeWheel,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 196,
                width: 196,
                child: FortuneWheel(
                  selected: _selected.stream,
                  animateFirst: false,
                  hapticImpact: HapticImpact.light,
                  duration: const Duration(milliseconds: 2200),
                  onAnimationEnd: () {
                    if (mounted) {
                      setState(() {
                        _spinning = false;
                        _finished = true;
                      });
                    }
                  },
                  items: [
                    for (var i = 0; i < BonusWheelPrize.values.length; i++)
                      FortuneItem(
                        style: FortuneItemStyle(
                          color: _sliceColors[i % _sliceColors.length],
                          borderColor: Colors.white,
                          borderWidth: 2,
                          textStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        child: Text(
                            localizedBonusWheelPrize(
                                BonusWheelPrize.values[i], l10n)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (_finished) ...[
                Text(
                  l10n.wonPrize(localizedBonusWheelPrize(prize, l10n)),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: AppColors.mintLip,
                  ),
                ),
                const SizedBox(height: 10),
                TactileButton(
                  onPressed: () => Navigator.of(context).pop(prize),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 10,
                  ),
                  child: Text(l10n.claimReward),
                ),
              ] else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: _spinning
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: Text(l10n.skip),
                    ),
                    const SizedBox(width: 8),
                    TactileButton(
                      onPressed: _spinning ? null : _spinNow,
                      backgroundColor: AppColors.goldLip,
                      lipColor: AppColors.gold,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 10,
                      ),
                      child: Text(_spinning ? l10n.spinning : l10n.spin),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
