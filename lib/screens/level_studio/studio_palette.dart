import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../studio/studio_level.dart';
import '../../ui/components/splash_badge.dart';
import '../../ui/tokens/splash_tokens.dart';

/// Compact tool / gadget / scene / target palette for Level Studio.
class StudioPalette extends StatelessWidget {
  const StudioPalette({
    super.key,
    required this.level,
    required this.atCap,
    required this.onAdd,
    required this.onScene,
    required this.onTarget,
  });

  final StudioLevel level;
  final bool atCap;
  final ValueChanged<StudioObjectKind> onAdd;
  final ValueChanged<LevelScene> onScene;
  final ValueChanged<TargetKind> onTarget;

  static const _tools = <(StudioObjectKind, String, IconData)>[
    (StudioObjectKind.bumper, 'Bumper', Icons.circle_outlined),
    (StudioObjectKind.mirror, 'Mirror', Icons.horizontal_rule_rounded),
    (StudioObjectKind.bouncePad, 'Spring', Icons.crop_landscape_rounded),
    (StudioObjectKind.splitter, 'Split', Icons.call_split_rounded),
    (StudioObjectKind.slowMo, 'Slow-mo', Icons.slow_motion_video_rounded),
    (StudioObjectKind.windTunnel, 'Wind', Icons.air_rounded),
    (StudioObjectKind.gravityFlip, 'Flip-G', Icons.swap_vert_rounded),
    (StudioObjectKind.propDuck, 'Duck', Icons.emoji_nature_rounded),
    (StudioObjectKind.propCup, 'Cup', Icons.local_cafe_rounded),
    (StudioObjectKind.propBall, 'Ball', Icons.sports_volleyball_rounded),
    (StudioObjectKind.propSeesaw, 'Seesaw', Icons.balance_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Gadgets ${level.objectCount}/${StudioLevel.maxObjects}',
            style: t.label.copyWith(color: t.ink),
          ),
          SizedBox(height: t.space1),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final tool in _tools)
                Semantics(
                  button: true,
                  label: 'Add ${tool.$2}',
                  enabled: !atCap,
                  child: ActionChip(
                    avatar: Icon(tool.$3, size: 16),
                    label: Text(tool.$2, style: t.caption),
                    onPressed: atCap ? null : () => onAdd(tool.$1),
                  ),
                ),
            ],
          ),
          SizedBox(height: t.space2),
          Text(l10n.studioScene, style: t.label.copyWith(color: t.ink)),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final s in LevelScene.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: ChoiceChip(
                      selected: level.scene == s,
                      label: Text(s.name, style: t.caption),
                      onSelected: (_) => onScene(s),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: t.space1),
          Text(l10n.studioTarget, style: t.label.copyWith(color: t.ink)),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final k in TargetKind.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: ChoiceChip(
                      selected: level.targetKind == k,
                      label: Text(k.name, style: t.caption),
                      onSelected: (_) => onTarget(k),
                    ),
                  ),
              ],
            ),
          ),
          if (atCap) ...[
            SizedBox(height: t.space1),
            SplashBadge(
              label: 'Object cap reached',
              kind: SplashBadgeKind.locked,
            ),
          ],
        ],
      ),
    );
  }
}
