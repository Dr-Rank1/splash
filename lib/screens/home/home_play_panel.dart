import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../data/levels.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/components/splash_button.dart';
import '../../ui/tokens/splash_tokens.dart';
import 'home_mode_carousel.dart';

/// Giant PLAY CTA + mode carousel for the right/home action column.
class HomePlayPanel extends StatelessWidget {
  const HomePlayPanel({
    super.key,
    required this.progress,
    required this.onPlay,
    required this.onModeSelected,
    this.compact = false,
    this.pulsePlay = false,
  });

  final PlayerProgress progress;
  final void Function(Offset globalOrigin) onPlay;
  final void Function(HomeModeId id, Offset? origin) onModeSelected;
  final bool compact;
  final bool pulsePlay;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final stageIndex = progress.highestUnlockedLevel.clamp(
      1,
      LevelCatalog.allCampaignAndPuzzles.length,
    );
    final stage = LevelCatalog.forCampaignIndex(stageIndex);
    final reduced = progress.reducedMotion;

    Widget play = Semantics(
      button: true,
      label:
          '${l10n.play}. ${l10n.playStageSubtitle(stageIndex, l10n.levelTitle(stage.index))}',
      child: Builder(
        builder: (ctx) {
          return SplashButton(
            key: const ValueKey('home_play_button'),
            variant: SplashButtonVariant.primary,
            size: SplashButtonSize.l,
            expanded: true,
            onPressed: () {
              final box = ctx.findRenderObject() as RenderBox?;
              final origin =
                  box?.localToGlobal(box.size.center(Offset.zero)) ??
                      Offset.zero;
              onPlay(origin);
            },
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.play,
                        style: t.title.copyWith(
                          color: const Color(0xFF0F2A47),
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        l10n.playStageSubtitle(
                          stageIndex,
                          l10n.levelTitle(stage.index),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.caption.copyWith(
                          color:
                              const Color(0xFF0F2A47).withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.play_arrow_rounded,
                  size: 34,
                  color: Color(0xFF0F2A47),
                ),
              ],
            ),
          );
        },
      ),
    );

    if (pulsePlay && !reduced) {
      play = play
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scale(
            begin: const Offset(1, 1),
            end: const Offset(1.04, 1.04),
            duration: 700.ms,
            curve: Curves.easeInOut,
          );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = compact ? t.space2 : t.space3;
        final playReserve = compact ? 56.0 : 64.0;
        final maxCarousel =
            (constraints.maxHeight - playReserve - gap).clamp(56.0, 112.0);
        final carouselH =
            compact ? maxCarousel.clamp(56.0, 84.0) : maxCarousel;

        final column = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment:
              compact ? MainAxisAlignment.start : MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            play,
            SizedBox(height: gap),
            HomeModeCarousel(
              progress: progress,
              onSelected: onModeSelected,
              height: carouselH,
            ),
          ],
        );

        final fitted = FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth),
            child: column,
          ),
        );

        if (reduced) return fitted;
        return fitted
            .animate()
            .fadeIn(delay: 80.ms, duration: 280.ms)
            .slideX(
              begin: 0.05,
              end: 0,
              duration: 320.ms,
              curve: Curves.easeOutCubic,
            );
      },
    );
  }
}
