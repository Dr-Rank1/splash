import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/ui.dart';

/// Stat chip strip with optional NEW BEST ribbons.
class WinStatChips extends StatelessWidget {
  const WinStatChips({
    super.key,
    required this.result,
    required this.visible,
    required this.reducedMotion,
    this.isNewBestAccuracy = false,
    this.isNewBestStars = false,
  });

  final LevelResult result;
  final bool visible;
  final bool reducedMotion;
  final bool isNewBestAccuracy;
  final bool isNewBestStars;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chips = [
      _ChipSpec(
        label: l10n.accuracy,
        value: (result.accuracy * 100).round(),
        suffix: '%',
        newBest: isNewBestAccuracy,
      ),
      _ChipSpec(
        label: l10n.statMess,
        value: (result.messPercent * 100).round(),
        suffix: '%',
      ),
      _ChipSpec(
        label: l10n.statTime,
        value: result.elapsedSec.round(),
        suffix: 's',
      ),
      _ChipSpec(
        label: l10n.bestCombo,
        value: result.maxCombo,
        prefix: 'x',
        newBest: isNewBestStars && result.maxCombo > 0,
      ),
      _ChipSpec(
        label: l10n.bullseye,
        value: (result.bullseyeRatio * 100).round(),
        suffix: '%',
      ),
    ];

    Widget row = Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < chips.length; i++)
          _buildChip(
            chips[i],
            countUp: visible && !reducedMotion,
            delayMs: reducedMotion ? 0 : 220 + i * 60,
            visible: visible,
            reducedMotion: reducedMotion,
          ),
      ],
    );

    return row;
  }

  Widget _buildChip(
    _ChipSpec spec, {
    required bool countUp,
    required int delayMs,
    required bool visible,
    required bool reducedMotion,
  }) {
    final chip = _StatChip(spec: spec, countUp: countUp);
    if (reducedMotion || !visible) return chip;
    return chip
        .animate()
        .slideY(
          begin: 0.4,
          end: 0,
          duration: delayMs.ms,
          curve: Curves.easeOutCubic,
        )
        .fadeIn(duration: 180.ms);
  }
}

class _ChipSpec {
  const _ChipSpec({
    required this.label,
    required this.value,
    this.prefix,
    this.suffix,
    this.newBest = false,
  });

  final String label;
  final int value;
  final String? prefix;
  final String? suffix;
  final bool newBest;
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.spec, required this.countUp});

  final _ChipSpec spec;
  final bool countUp;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: t.space3,
            vertical: t.space2,
          ),
          decoration: BoxDecoration(
            color: t.glass,
            borderRadius: BorderRadius.circular(t.radiusMd),
            border: Border.all(color: t.glassBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(spec.label, style: t.caption.copyWith(color: t.inkSoft)),
              AnimatedFlipCounter(
                value: countUp ? spec.value : 0,
                prefix: spec.prefix,
                suffix: spec.suffix,
                duration: const Duration(milliseconds: 480),
                curve: Curves.easeOutCubic,
                textStyle: t.label.copyWith(color: t.azureDeep),
              ),
            ],
          ),
        ),
        if (spec.newBest)
          Positioned(
            top: -10,
            right: -6,
            child: SplashBadge(
              label: context.l10n.newBest,
              kind: SplashBadgeKind.legendary,
            ),
          ),
      ],
    );
  }
}

/// Chapter-unlocked celebration card.
class ChapterUnlockedCard extends StatelessWidget {
  const ChapterUnlockedCard({
    super.key,
    required this.chapterTitle,
  });

  final String chapterTitle;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Semantics(
      label: l10n.chapterUnlockedTitle,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(t.space3),
        decoration: BoxDecoration(
          gradient: t.heroGradient,
          borderRadius: BorderRadius.circular(t.radiusMd),
          boxShadow: t.shadowColored(t.azureDeep),
        ),
        child: Column(
          children: [
            Icon(Icons.lock_open_rounded, color: Colors.white, size: 28),
            SizedBox(height: t.space1),
            Text(
              l10n.chapterUnlockedTitle,
              style: t.title.copyWith(color: Colors.white),
            ),
            Text(
              l10n.chapterUnlockedBody(chapterTitle),
              textAlign: TextAlign.center,
              style: t.body.copyWith(color: Colors.white.withValues(alpha: 0.92)),
            ),
          ],
        ),
      ),
    );
  }
}
