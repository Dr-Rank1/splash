import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/components/currency_pill.dart';
import '../../ui/tokens/splash_tokens.dart';
import 'hud_glass.dart';

/// Top-right CurrencyPill + supply pouch toggle with count badge.
class TopRightHud extends StatelessWidget {
  const TopRightHud({
    super.key,
    required this.coins,
    required this.supplyCount,
    required this.pouchOpen,
    required this.onTogglePouch,
    this.showPouch = true,
    this.compact = false,
  });

  final int coins;
  final int supplyCount;
  final bool pouchOpen;
  final VoidCallback onTogglePouch;
  final bool showPouch;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final size = compact ? 40.0 : 44.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CurrencyPill(coins: coins),
        if (showPouch) ...[
          SizedBox(width: t.space2),
          Semantics(
            button: true,
            label: l10n.supplyPouch,
            child: Tooltip(
              message: l10n.supplyPouch,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTogglePouch,
                  customBorder: const CircleBorder(),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: size,
                        height: size,
                        decoration: hudGlassDecoration(
                          t,
                          emphasize: pouchOpen,
                          radius: BorderRadius.circular(size),
                        ),
                        child: Icon(
                          Icons.backpack_rounded,
                          color: pouchOpen ? t.azureDeep : t.ink,
                          size: size * 0.42,
                        ),
                      ),
                      if (supplyCount > 0)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: t.coral,
                              borderRadius:
                                  BorderRadius.circular(t.radiusPill),
                            ),
                            child: Text(
                              '$supplyCount',
                              style: t.caption.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Active mid-round boost kinds with stock remaining.
List<SupplyKind> activeBoostKinds(Map<SupplyKind, int> supplies) {
  return [
    SupplyKind.extraTime,
    SupplyKind.steadyHand,
    SupplyKind.reserveTank,
  ].where((k) => (supplies[k] ?? 0) > 0).toList();
}
