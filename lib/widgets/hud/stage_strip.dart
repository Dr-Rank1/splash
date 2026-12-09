import 'dart:async';

import 'package:flutter/material.dart';

import '../../hud/hud_logic.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/tokens/splash_tokens.dart';
import 'hud_glass.dart';

/// Top-center stage strip: fading title, hearts, combo chip, mode line.
class StageStrip extends StatefulWidget {
  const StageStrip({
    super.key,
    required this.level,
    required this.lives,
    required this.maxLives,
    required this.mode,
    required this.comboStreak,
    this.endlessScore = 0,
    this.blitzRemainingSec,
    this.blitzCleared = 0,
    this.partyTurnLabel,
    this.p1DuelFill,
    this.p2DuelFill,
    this.stealthNoise,
    this.badgeLabelOverride,
    this.reducedMotion = false,
    this.titleHoldSec = 3.0,
    this.timeAttackElapsedSec,
  });

  final LevelConfig level;
  final int lives;
  final int maxLives;
  final GameMode mode;
  final int comboStreak;
  final int endlessScore;
  final double? blitzRemainingSec;
  final int blitzCleared;
  final String? partyTurnLabel;
  final double? p1DuelFill;
  final double? p2DuelFill;
  final double? stealthNoise;
  final String? badgeLabelOverride;
  final bool reducedMotion;
  final double titleHoldSec;

  /// When set, shows a live Time Attack stopwatch.
  final double? timeAttackElapsedSec;

  @override
  State<StageStrip> createState() => _StageStripState();
}

class _StageStripState extends State<StageStrip> {
  bool _showTitle = true;
  Timer? _titleTimer;

  @override
  void initState() {
    super.initState();
    _scheduleTitleFade();
  }

  @override
  void didUpdateWidget(covariant StageStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.level.index != widget.level.index) {
      _showTitle = true;
      _scheduleTitleFade();
    }
  }

  @override
  void dispose() {
    _titleTimer?.cancel();
    super.dispose();
  }

  void _scheduleTitleFade() {
    _titleTimer?.cancel();
    _titleTimer = Timer(
      Duration(milliseconds: (widget.titleHoldSec * 1000).round()),
      () {
        if (mounted) setState(() => _showTitle = false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final levelTitle = l10n.levelTitle(widget.level.index);
    final ta = widget.timeAttackElapsedSec;
    final modeLine = ta != null
        ? 'Time Attack · ${ta.toStringAsFixed(1)}s'
        : widget.badgeLabelOverride ??
        switch (widget.mode) {
          GameMode.sandbox => levelTitle,
          GameMode.endless =>
            l10n.endlessBadge(widget.level.index, widget.endlessScore),
          GameMode.blitz => l10n.blitzBadge(
              widget.blitzCleared,
              (widget.blitzRemainingSec ?? 60).ceil(),
            ),
          GameMode.daily => l10n.dailyStageLine(levelTitle),
          GameMode.stealth =>
            l10n.stealthTitle(widget.level.index, levelTitle),
          GameMode.partyPass => l10n.partyStageLine(
              widget.partyTurnLabel ?? 'P1',
              levelTitle,
            ),
          GameMode.burstPuzzle => l10n.burstBadge(widget.level.index),
          GameMode.bossRush =>
            l10n.bossRushTitle(widget.level.index, levelTitle),
          GameMode.splitDuel => l10n.duelFillLine(
              ((widget.p1DuelFill ?? 0) * 100).round(),
              ((widget.p2DuelFill ?? 0) * 100).round(),
            ),
          _ => l10n.stageLine(widget.level.index, levelTitle),
        };

    final tier = comboTierFor(widget.comboStreak);
    final blitzUrgent = widget.blitzRemainingSec != null &&
        isBlitzUrgent(widget.blitzRemainingSec!);
    final showHearts = widget.mode != GameMode.sandbox &&
        widget.mode != GameMode.blitz &&
        widget.mode != GameMode.splitDuel;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: t.space3,
        vertical: t.space2,
      ),
      decoration: hudGlassDecoration(t, warning: blitzUrgent),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedOpacity(
            opacity: _showTitle ? 1 : 0,
            duration: widget.reducedMotion ? Duration.zero : t.durationSlow,
            child: Text(
              levelTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.caption.copyWith(
                color: t.inkSoft,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: AnimatedDefaultTextStyle(
                  duration: widget.reducedMotion
                      ? Duration.zero
                      : t.durationFast,
                  style: t.label.copyWith(
                    color: blitzUrgent ? t.coral : t.ink,
                    fontWeight: FontWeight.w800,
                  ),
                  child: Text(
                    modeLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (showHearts) ...[
                SizedBox(width: t.space2),
                ...List.generate(widget.maxLives, (i) {
                  final filled = i < widget.lives;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: AnimatedScale(
                      scale: filled ? 1.0 : 0.82,
                      duration: widget.reducedMotion
                          ? Duration.zero
                          : t.durationFast,
                      child: Icon(
                        filled
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 14,
                        color: filled ? t.coral : t.inkSoft,
                      ),
                    ),
                  );
                }),
              ],
              if (widget.mode == GameMode.stealth &&
                  widget.stealthNoise != null) ...[
                SizedBox(width: t.space2),
                Icon(Icons.hearing_rounded, size: 13, color: t.violet),
                Text(
                  '${(widget.stealthNoise! * 100).round()}%',
                  style: t.caption.copyWith(color: t.violet),
                ),
              ],
              AnimatedSwitcher(
                duration: widget.reducedMotion
                    ? Duration.zero
                    : t.durationNormal,
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: tier == ComboTier.none
                    ? const SizedBox.shrink(key: ValueKey('none'))
                    : Transform.scale(
                        key: ValueKey(tier),
                        scale: tier.scale,
                        child: Container(
                          margin: EdgeInsets.only(left: t.space2),
                          padding: EdgeInsets.symmetric(
                            horizontal: t.space2,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            gradient: t.rewardGradient,
                            borderRadius: BorderRadius.circular(t.radiusPill),
                          ),
                          child: Text(
                            '${widget.comboStreak}x',
                            style: t.caption.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
