import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/game_models.dart';
import '../theme/app_theme.dart';
import 'tactile_ui.dart';

/// Bright clean Victory (with confetti & coin reward), Attempt Failed,
/// Game Over (with optional Extra Chance continue), and Pause modal overlay.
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

  @override
  State<GameOverlayModal> createState() => _GameOverlayModalState();
}

class _GameOverlayModalState extends State<GameOverlayModal> {
  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(milliseconds: 1400));
    if (widget.phase == GamePhase.won && !widget.reducedMotion) {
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
    final card = Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: const [
          BoxShadow(color: AppColors.borderLip, offset: Offset(0, 5)),
        ],
      ),
      child: switch (widget.phase) {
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
          if (widget.phase == GamePhase.won && !widget.reducedMotion)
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
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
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
        ],
      ),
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
    final isCampaignFinale =
        widget.mode != GameMode.endless && !widget.hasNextLevel && res.levelIndex == 24;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isCampaignFinale) ...[
          const Icon(Icons.emoji_events_rounded,
              size: 40, color: AppColors.gold),
          const SizedBox(height: 4),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (i) {
            final earned = i < res.stars;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Icon(
                earned ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 36,
                color: earned ? AppColors.gold : AppColors.borderLip,
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        Text(
          isCampaignFinale
              ? 'All 24 Levels Mastered!'
              : (widget.mode == GameMode.endless
                  ? 'Clean Splash!'
                  : 'Level ${res.levelIndex} Clear!'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: AppColors.mintLip,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _StatPill(
              label: 'ACCURACY',
              value: '${(res.accuracy * 100).round()}%',
              color: AppColors.azure,
            ),
            _StatPill(
              label: 'BULLSEYE',
              value: '${(res.bullseyeRatio * 100).round()}%',
              color: AppColors.gold,
            ),
            _StatPill(
              label: 'COINS',
              value: '+${res.coinsEarned}',
              color: AppColors.goldLip,
            ),
          ],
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
        const Text(
          'Run Over!',
          style: TextStyle(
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
        if (showContinueOption) ...[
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
                      : 'Continue (+1 Life • ${SupplyKind.extraChance.cost} 🪙)',
                ),
              ),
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
      FailReason.patienceOut => 'Patience Ran Out!',
      FailReason.messOverflow => 'Too Much Mess!',
      FailReason.bladderEmpty => 'Out of Steam!',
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
      FailReason.none => 'Give it another shot.',
    };
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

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
          Text(
            value,
            style: TextStyle(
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
