import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import 'tactile_ui.dart';

/// Quiet, non-pushy Supply Bag dialog where players can spend earned coins
/// on extra patience time, extra chances, steady aim, or reserve tank boosts.
class SupplyShopDialog extends StatelessWidget {
  const SupplyShopDialog({
    super.key,
    required this.progress,
    required this.onPurchase,
  });

  final PlayerProgress progress;
  final ValueChanged<SupplyKind> onPurchase;

  IconData _iconFor(SupplyKind kind) {
    return switch (kind) {
      SupplyKind.extraTime => Icons.timer_rounded,
      SupplyKind.extraChance => Icons.favorite_rounded,
      SupplyKind.steadyHand => Icons.gps_fixed_rounded,
      SupplyKind.reserveTank => Icons.water_drop_rounded,
    };
  }

  Color _colorFor(SupplyKind kind) {
    return switch (kind) {
      SupplyKind.extraTime => AppColors.mint,
      SupplyKind.extraChance => AppColors.coral,
      SupplyKind.steadyHand => AppColors.gold,
      SupplyKind.reserveTank => AppColors.azure,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Supply Bag',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.monetization_on_rounded,
                            size: 16, color: AppColors.goldLip),
                        const SizedBox(width: 4),
                        Text(
                          '${progress.coins} Coins',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AppColors.ink),
                  ),
                ],
              ),
              const Text(
                'Earn coins naturally by clearing levels. All levels are balanced to beat without boosts—use supplies whenever you want an edge.',
                style: TextStyle(fontSize: 12, color: AppColors.inkSecondary),
              ),
              const SizedBox(height: 14),
              ...SupplyKind.values.map((kind) {
                final stock = progress.stockOf(kind);
                final canAfford = progress.coins >= kind.cost;
                final full = stock >= kind.maxStock;
                final color = _colorFor(kind);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppColors.canvas,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border, width: 1.3),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(_iconFor(kind),
                              color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    kind.title,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Stock: $stock/${kind.maxStock}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.inkSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                kind.description,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.inkSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        TactileButton(
                          onPressed: (!canAfford || full)
                              ? null
                              : () => onPurchase(kind),
                          backgroundColor:
                              full ? AppColors.surfaceAlt : AppColors.azure,
                          lipColor:
                              full ? AppColors.borderLip : AppColors.azureLip,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          lipHeight: 3,
                          child: Text(
                            full ? 'Full' : '${kind.cost} 🪙',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
