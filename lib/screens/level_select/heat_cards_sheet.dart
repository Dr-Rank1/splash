import 'package:flutter/material.dart';

import '../../config/economy_config.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/components/splash_bottom_sheet.dart';
import '../../ui/components/splash_button.dart';
import '../../ui/tokens/splash_tokens.dart';

/// Heat modifiers as flip-toggling visual cards in a bottom sheet.
Future<void> showHeatCardsSheet({
  required BuildContext context,
  required PlayerProgress progress,
  required ValueChanged<PlayerProgress> onProgressChanged,
  required VoidCallback onTapSfx,
}) {
  var live = progress;
  return showSplashBottomSheet<void>(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModal) {
          final t = ctx.tokens;
          final l10n = ctx.l10n;
          final active = live.activeModifiers;
          return Padding(
            padding: EdgeInsets.fromLTRB(t.space4, t.space2, t.space4, t.space4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.heatCardsTitle, style: t.h2.copyWith(color: t.ink)),
                SizedBox(height: t.space3),
                Wrap(
                  spacing: t.space3,
                  runSpacing: t.space3,
                  children: ChallengeModifier.values.map((m) {
                    final on = active.contains(m);
                    return _HeatFlipCard(
                      title: l10n.modifierTitle(m),
                      description: l10n.modifierDesc(m),
                      bonus: l10n.heatBonusTotal(
                        EconomyConfig.heatCoinBonusPercent,
                      ),
                      icon: _iconFor(m),
                      selected: on,
                      onToggle: () {
                        onTapSfx();
                        final next = {...active};
                        if (on) {
                          next.remove(m);
                        } else {
                          next.add(m);
                        }
                        live = live.copyWith(activeModifiers: next);
                        onProgressChanged(live);
                        setModal(() {});
                      },
                    );
                  }).toList(),
                ),
                SizedBox(height: t.space4),
                SplashButton(
                  expanded: true,
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.done),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

IconData _iconFor(ChallengeModifier m) => switch (m) {
      ChallengeModifier.foggyMirror => Icons.cloud_rounded,
      ChallengeModifier.microTarget => Icons.compress_rounded,
      ChallengeModifier.monsoon => Icons.air_rounded,
      ChallengeModifier.heavyGravity => Icons.vertical_align_bottom_rounded,
    };

class _HeatFlipCard extends StatelessWidget {
  const _HeatFlipCard({
    required this.title,
    required this.description,
    required this.bonus,
    required this.icon,
    required this.selected,
    required this.onToggle,
  });

  final String title;
  final String description;
  final String bonus;
  final IconData icon;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final width = MediaQuery.sizeOf(context).width > 700 ? 200.0 : 150.0;
    return Semantics(
      button: true,
      selected: selected,
      label: '$title. $description',
      child: GestureDetector(
        onTap: onToggle,
        child: AnimatedContainer(
          duration: t.durationNormal,
          width: width,
          padding: EdgeInsets.all(t.space3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(t.radiusMd),
            gradient: selected ? t.dangerGradient : null,
            color: selected ? null : t.glass,
            border: Border.all(
              color: selected ? t.coral : t.glassBorder,
              width: 1.5,
            ),
            boxShadow: t.shadowColored(
              selected ? t.coral : t.azureDeep.withValues(alpha: 0.3),
            ),
          ),
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(selected ? 0.08 : -0.04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                color: selected ? Colors.white : t.coral,
              ),
              SizedBox(height: t.space2),
              Text(
                title,
                style: t.label.copyWith(
                  color: selected ? Colors.white : t.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: t.caption.copyWith(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.9)
                      : t.inkSoft,
                ),
              ),
              SizedBox(height: t.space2),
              Text(
                bonus,
                style: t.caption.copyWith(
                  color: selected ? Colors.white : t.goldDeep,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                selected ? l10n.heatFlipOn : l10n.heatFlipOff,
                style: t.caption.copyWith(
                  color: selected ? Colors.white70 : t.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
