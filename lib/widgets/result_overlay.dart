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

import '../data/levels.dart';
import '../models/game_models.dart';
import '../services/share_service.dart';
import '../theme/app_theme.dart';
import 'tactile_ui.dart';

enum BonusWheelPrize {
  coins15('coins_15', '+15 Coins', coins: 15),
  coins30('coins_30', '+30 Coins', coins: 30),
  coins50('coins_50', '+50 Jackpot', coins: 50),
  extraTime('extra_time', '+1 Extra Time', coins: 5, supply: SupplyKind.extraTime),
  steadyHand('steady_hand', '+1 Steady Hand', coins: 5, supply: SupplyKind.steadyHand),
  reserveTank('reserve_tank', '+1 Reserve Tank', coins: 5, supply: SupplyKind.reserveTank);

  const BonusWheelPrize(this.id, this.label, {required this.coins, this.supply});
  final String id;
  final String label;
  final int coins;
  final SupplyKind? supply;
}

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
    try {
      final boundary =
          _postcardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final img = await boundary.toImage(pixelRatio: 2.0);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      if (data != null) {
        await ShareService.sharePng(
          data.buffer.asUint8List(),
          'Cleared Lv.${res.levelIndex} on Splash! with ${(res.accuracy * 100).round()}% accuracy!',
        );
      }
    } catch (_) {
      await ShareService.shareText(
        'I cleared Level ${res.levelIndex} in Splash! with ${(res.accuracy * 100).round()}% accuracy!',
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
                child: widget.reducedMotion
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.group_rounded, size: 40, color: AppColors.violet),
        const SizedBox(height: 6),
        const Text(
          'Pass Phone to Player 2!',
          style: TextStyle(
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
            child: const Center(child: Text('Start Player 2 Turn')),
          ),
        ),
      ],
    );
  }

  Widget _buildPaused() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.pause_circle_filled_rounded,
            size: 40, color: AppColors.azure),
        const SizedBox(height: 6),
        const Text(
          'Game Paused',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Take a breather—the target is waiting.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.inkSecondary, fontSize: 13),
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
                child: const Center(child: Text('Menu')),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TactileButton(
                onPressed: widget.onRetry,
                backgroundColor: AppColors.gold,
                lipColor: AppColors.goldLip,
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: const Center(child: Text('Restart')),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TactileButton(
                onPressed: widget.onResume,
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: const Center(child: Text('Resume')),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWon() {
    final res = widget.result!;
    final isFinale = widget.mode == GameMode.campaignSingle &&
        res.levelIndex >= LevelCatalog.allCampaignAndPuzzles.length;
    final hasReplay = res.replayFrames.length >= 2;
    final headline = switch (widget.mode) {
      GameMode.partyPass || GameMode.splitDuel =>
        res.partySummary ?? '2P Match Complete',
      GameMode.blitz => 'Blitz Complete (${res.blitzCleared})',
      GameMode.daily => 'Daily Cleared',
      GameMode.stealth => 'Stealth Clear',
      GameMode.burstPuzzle => 'Burst Complete',
      GameMode.bossRush => 'Boss Defeated',
      GameMode.endless => 'Clean Splash',
      _ => isFinale
          ? 'All Stages Mastered'
          : 'Stage ${res.levelIndex} Clear',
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
                        label: 'ACCURACY',
                        value: (res.accuracy * 100).round(),
                        suffix: '%',
                        color: AppColors.azure,
                      ),
                      _AnimatedStatPill(
                        label: 'BULLSEYE',
                        value: (res.bullseyeRatio * 100).round(),
                        suffix: '%',
                        color: AppColors.gold,
                      ),
                      _AnimatedStatPill(
                        label: 'COINS',
                        value: res.coinsEarned,
                        prefix: '+',
                        color: AppColors.goldLip,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${res.bullseyeHits} Bullseye • ${res.normalHits} In • ${res.rimHits} Rim • ${res.messHits} Spill',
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
                    'Swipe to mop spills (${(_mopProgress * 100).round()}%)  +5',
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
          const Text(
            'Floor Squeaky Clean! +5 Coins Bonus!',
            style: TextStyle(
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
                  _showReplay ? 'Hide Replay' : 'Replay',
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                ),
              ),
            TextButton.icon(
              onPressed: () => _sharePostcard(res),
              icon: const Icon(Icons.ios_share_rounded, size: 15),
              label: const Text(
                'Share Postcard',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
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
                  label: const Text(
                    'Lucky Spin',
                    style: TextStyle(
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
                  label: const Text(
                    'Ad Spin',
                    style: TextStyle(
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
                      '${a.title} (+${a.rewardCoins})',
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
                child: const Center(child: Text('Menu')),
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
                child: const Center(child: Text('Replay')),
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
                  child: const Center(child: Text('Next Level')),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildLostAttempt() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.warning_rounded, size: 36, color: AppColors.gold),
        const SizedBox(height: 6),
        Text(
          _failHeadline(widget.failReason),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${_failBody(widget.failReason)} (${widget.livesLeft} ${widget.livesLeft == 1 ? 'life' : 'lives'} left)',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AppColors.inkSecondary),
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
                child: const Center(child: Text('Menu')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: TactileButton(
                onPressed: widget.onRetry,
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: const Center(child: Text('Try Again')),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGameOver() {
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
              ? 'Time’s Up!'
              : 'Run Over!',
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: AppColors.coral,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _failBody(widget.failReason),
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
                      ? 'Use Extra Chance (${widget.extraChanceStock} in bag)'
                      : 'Continue (+1 Life • ${SupplyKind.extraChance.cost})',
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
              label: const Text('Watch Short Ad -> Free +1 Life'),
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
                child: const Center(child: Text('Main Menu')),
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
                        ? 'Restart From Level 1'
                        : 'New Run',
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _failHeadline(FailReason r) {
    return switch (r) {
      FailReason.patienceOut => 'Focus Lost!',
      FailReason.messOverflow => 'Too Much Mess!',
      FailReason.bladderEmpty => 'Out of Steam!',
      FailReason.wokeSleeper => 'Shhh—They Woke Up!',
      FailReason.blitzTimeUp => 'Clock Expired!',
      FailReason.none => 'Oops!',
    };
  }

  String _failBody(FailReason r) {
    return switch (r) {
      FailReason.patienceOut =>
        'You waited too long without flowing and lost focus.',
      FailReason.messOverflow =>
        'Too many stray splashes missed the target!',
      FailReason.bladderEmpty =>
        'Your tank ran dry before the target reached 100%.',
      FailReason.wokeSleeper =>
        'Loud rim hits & spills woke the sleeping buddy!',
      FailReason.blitzTimeUp =>
        widget.result != null
            ? 'You cleared ${widget.result!.blitzCleared} Blitz targets before time ran out!'
            : '60-second Blitz clock ran out!',
      FailReason.none => 'Give it another shot.',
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
              const Text(
                'Bonus Prize Wheel',
                style: TextStyle(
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
                        child: Text(BonusWheelPrize.values[i].label),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (_finished) ...[
                Text(
                  'Won ${prize.label}!',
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
                  child: const Text('Claim Reward'),
                ),
              ] else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: _spinning
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text('Skip'),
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
                      child: Text(_spinning ? 'Spinning...' : 'Spin!'),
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
