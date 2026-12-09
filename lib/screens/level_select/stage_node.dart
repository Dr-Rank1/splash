import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/tokens/splash_tokens.dart';

enum StageNodeState { locked, current, completed }

/// Circular stage node on the chapter path.
class StageNode extends StatelessWidget {
  const StageNode({
    super.key,
    required this.level,
    required this.state,
    required this.stars,
    required this.onTap,
    required this.reducedMotion,
    this.showAvatar = false,
    this.hat = CharacterHat.stageDefault,
  });

  final LevelConfig level;
  final StageNodeState state;
  final int stars;
  final VoidCallback? onTap;
  final bool reducedMotion;
  final bool showAvatar;
  final CharacterHat hat;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final label = switch (state) {
      StageNodeState.locked => l10n.lockedStage,
      StageNodeState.current => l10n.currentStage,
      StageNodeState.completed => l10n.completedStage,
    };

    Widget ring = Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: state == StageNodeState.locked
            ? t.line
            : t.surface.withValues(alpha: 0.95),
        border: Border.all(
          color: state == StageNodeState.current
              ? t.azure
              : state == StageNodeState.completed
                  ? t.gold
                  : t.inkSoft.withValues(alpha: 0.35),
          width: state == StageNodeState.current ? 3 : 2,
        ),
        boxShadow: state == StageNodeState.locked
            ? null
            : t.shadowColored(t.azureDeep.withValues(alpha: 0.25)),
      ),
      child: Icon(
        state == StageNodeState.locked
            ? Icons.lock_rounded
            : _targetIcon(level.targetKind),
        color: state == StageNodeState.locked
            ? t.inkSoft
            : state == StageNodeState.current
                ? t.azureDeep
                : t.goldDeep,
        size: 24,
      ),
    );

    if (state == StageNodeState.current && !reducedMotion) {
      ring = ring
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scale(
            begin: const Offset(1, 1),
            end: const Offset(1.08, 1.08),
            duration: 900.ms,
            curve: Curves.easeInOut,
          );
    }

    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      label: '${l10n.levelTitle(level.index)}. $label',
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 72,
          height: 86,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ring,
                  if (state == StageNodeState.completed) ...[
                    SizedBox(height: t.space1),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(3, (i) {
                        return Icon(
                          i < stars
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 12,
                          color: i < stars ? t.gold : t.inkSoft,
                        );
                      }),
                    ),
                  ],
                  if (state == StageNodeState.current)
                    reducedMotion
                        ? Icon(
                            Icons.play_arrow_rounded,
                            color: t.azureDeep,
                            size: 18,
                          )
                        : Icon(
                            Icons.play_arrow_rounded,
                            color: t.azureDeep,
                            size: 18,
                          )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .moveY(begin: 0, end: -3, duration: 700.ms),
                ],
              ),
              if (showAvatar)
                Positioned(
                  top: -18,
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: t.azure.withValues(alpha: 0.2),
                    child: Icon(Icons.face_rounded, size: 14, color: t.azureDeep),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _targetIcon(TargetKind kind) => switch (kind) {
        TargetKind.toilet || TargetKind.goldenThrone || TargetKind.urinal =>
          Icons.wc_rounded,
        TargetKind.bush || TargetKind.birdbath => Icons.park_rounded,
        TargetKind.pond || TargetKind.oasis || TargetKind.fountain =>
          Icons.water_rounded,
        TargetKind.campfire || TargetKind.hotSpring => Icons.local_fire_department_rounded,
        TargetKind.bottle || TargetKind.bucket || TargetKind.sink =>
          Icons.science_rounded,
        TargetKind.rowboat => Icons.sailing_rounded,
        TargetKind.basketballHoop || TargetKind.golfCup || TargetKind.trophyCup =>
          Icons.sports_score_rounded,
        TargetKind.poolFloat => Icons.pool_rounded,
        _ => Icons.gps_fixed_rounded,
      };
}
