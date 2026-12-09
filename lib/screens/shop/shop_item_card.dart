import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../data/cosmetic_catalog.dart';
import '../../l10n/l10n_ext.dart';
import '../../ui/ui.dart';

/// Rarity-framed shop card with price / NEW / owned / equipped states.
class ShopItemCard extends StatelessWidget {
  const ShopItemCard({
    super.key,
    required this.offer,
    required this.title,
    required this.owned,
    required this.equipped,
    required this.showNew,
    required this.onTap,
  });

  final CosmeticOffer offer;
  final String title;
  final bool owned;
  final bool equipped;
  final bool showNew;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final (Color border, Color glow) = switch (offer.rarity) {
      CosmeticRarity.common => (const Color(0xFF94A3B8), t.azureDeep),
      CosmeticRarity.rare => (t.azure, t.azure),
      CosmeticRarity.epic => (t.violet, t.violet),
      CosmeticRarity.legendary => (t.gold, t.goldDeep),
    };

    Widget card = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(t.radiusMd),
        child: Ink(
          decoration: BoxDecoration(
            color: t.glass,
            borderRadius: BorderRadius.circular(t.radiusMd),
            border: Border.all(color: border, width: 2),
            boxShadow: t.shadowColored(glow),
          ),
          child: Padding(
            padding: EdgeInsets.all(t.space2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (showNew)
                      SplashBadge(label: l10n.shopNewBadge, kind: SplashBadgeKind.neu),
                    const Spacer(),
                    if (equipped)
                      SplashBadge(
                        label: l10n.shopEquipped,
                        kind: SplashBadgeKind.rare,
                      )
                    else if (owned)
                      SplashBadge(
                        label: l10n.shopOwned,
                        kind: SplashBadgeKind.locked,
                      ),
                  ],
                ),
                Expanded(
                  child: Center(
                    child: Icon(
                      _iconFor(offer),
                      size: 36,
                      color: border,
                    ),
                  ),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.caption.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: t.space1),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: t.space2,
                      vertical: t.space1,
                    ),
                    decoration: BoxDecoration(
                      color: t.gold.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(t.radiusPill),
                    ),
                    child: Text(
                      owned ? l10n.shopOwned : '${offer.cost}',
                      style: t.caption.copyWith(
                        color: t.goldDeep,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (offer.rarity == CosmeticRarity.legendary) {
      card = card
          .animate(onPlay: (c) => c.repeat())
          .shimmer(duration: 1800.ms, color: Colors.white54);
    }
    return Semantics(
      button: true,
      label: title,
      child: card,
    );
  }

  IconData _iconFor(CosmeticOffer o) => switch (o.kind) {
        CosmeticKind.hat => Icons.face_retouching_natural,
        CosmeticKind.stream => Icons.water_drop_rounded,
        CosmeticKind.pet => Icons.pets_rounded,
        CosmeticKind.theme => Icons.palette_rounded,
      };
}
