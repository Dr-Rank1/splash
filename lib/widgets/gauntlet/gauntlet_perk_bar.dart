import 'package:flutter/material.dart';

import '../../gauntlet/gauntlet_perks.dart';
import '../../l10n/l10n_ext.dart';
import '../../ui/tokens/splash_tokens.dart';

/// Compact icon strip of active Gauntlet perks for the run HUD.
class GauntletPerkBar extends StatelessWidget {
  const GauntletPerkBar({
    super.key,
    required this.perks,
    required this.round,
    required this.maxRounds,
    required this.lives,
    this.isBoss = false,
  });

  final List<PerkKind> perks;
  final int round;
  final int maxRounds;
  final int lives;
  final bool isBoss;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: t.space2, vertical: t.space1),
      decoration: BoxDecoration(
        color: t.glass,
        borderRadius: BorderRadius.circular(t.radiusSm),
        border: Border.all(color: t.glassBorder),
      ),
      child: Row(
        children: [
          Text(
            isBoss
                ? l10n.gauntletBossRound(round, maxRounds)
                : l10n.gauntletRound(round, maxRounds),
            style: t.caption.copyWith(
              color: isBoss ? t.coral : t.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(width: t.space2),
          Icon(Icons.favorite_rounded, size: 14, color: t.coral),
          SizedBox(width: t.space1),
          Text(lives.toString(), style: t.caption.copyWith(color: t.ink)),
          if (perks.isNotEmpty) ...[
            SizedBox(width: t.space2),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final p in perks)
                      Padding(
                        padding: EdgeInsets.only(right: t.space1),
                        child: Tooltip(
                          message: l10n.perkTitle(p),
                          child: Icon(
                            l10n.perkIcon(p),
                            size: 18,
                            color: switch (p.rarity) {
                              PerkRarity.common => t.azureDeep,
                              PerkRarity.rare => t.violet,
                              PerkRarity.legendary => t.goldDeep,
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ] else
            const Spacer(),
        ],
      ),
    );
  }
}
