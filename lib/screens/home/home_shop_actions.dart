import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../services/ad_service.dart';
import '../../services/sound_service.dart';
import '../../widgets/supply_shop_dialog.dart';

/// Opens the supply bag dialog and wires coin/scratch purchase callbacks.
Future<void> openHomeSupplyBag({
  required BuildContext context,
  required PlayerProgress progress,
  required SoundService soundService,
  required ValueChanged<PlayerProgress> onProgressChanged,
  AdService? adService,
}) {
  soundService.playUiTap();
  var dialogProgress = progress;
  return showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) {
        return SupplyShopDialog(
          progress: dialogProgress,
          onWatchRewardedCoins: adService != null
              ? () async {
                  final ok = await adService.showRewardedAd();
                  if (!ok || !context.mounted) return;
                  soundService.handleEngineEvent(EngineEvent.coinPickup);
                  final updated = dialogProgress.copyWith(
                    coins: dialogProgress.coins + 25,
                  );
                  onProgressChanged(updated);
                  if (ctx.mounted) {
                    setDialogState(() => dialogProgress = updated);
                  }
                  if (!soundService.testMode && context.mounted) {
                    final l10n = context.l10n;
                    toastification.show(
                      context: context,
                      type: ToastificationType.success,
                      style: ToastificationStyle.minimal,
                      title: Text(l10n.rewardCoins25Title),
                      description: Text(l10n.rewardCoins25Body),
                      autoCloseDuration: const Duration(seconds: 2),
                    );
                  }
                }
              : null,
          onUnlockAdScratch: adService != null
              ? () async {
                  final ok = await adService.showRewardedAd();
                  if (!ok || !context.mounted) return false;
                  soundService.playUiTap();
                  return true;
                }
              : null,
          onClaimScratchPrize: (prize) {
            final now = DateTime.now();
            final today = '${now.year}-${now.month}-${now.day}';
            final nextSupplies = {...dialogProgress.supplies};
            final supply = prize.bonusSupply;
            if (supply != null) {
              final cur = nextSupplies[supply] ?? 0;
              nextSupplies[supply] = (cur + 1).clamp(0, supply.maxStock);
            }
            soundService.handleEngineEvent(EngineEvent.coinPickup);
            final updated = dialogProgress.copyWith(
              coins: dialogProgress.coins + prize.bonusCoins,
              supplies: nextSupplies,
              dailyScratchDate: today,
            );
            onProgressChanged(updated);
            if (ctx.mounted) {
              setDialogState(() => dialogProgress = updated);
            }
            if (!soundService.testMode && context.mounted) {
              final l10n = context.l10n;
              toastification.show(
                context: context,
                type: ToastificationType.success,
                style: ToastificationStyle.minimal,
                title: Text(l10n.scratchTicketScratched),
                description: Text(switch (prize) {
                  ScratchPrizeKind.coins20 => l10n.scratchPrizeCoins20,
                  ScratchPrizeKind.coins35 => l10n.scratchPrizeCoins35,
                  ScratchPrizeKind.jackpotCoins50 =>
                    l10n.scratchPrizeJackpot50,
                  ScratchPrizeKind.extraTimePack => l10n.scratchPrizeExtraTime,
                  ScratchPrizeKind.steadyHandPack =>
                    l10n.scratchPrizeSteadyHand,
                  ScratchPrizeKind.reserveTankPack =>
                    l10n.scratchPrizeReserveTank,
                }),
                autoCloseDuration: const Duration(seconds: 2),
              );
            }
          },
          onProgressUpdated: (updated) {
            soundService.playUiTap();
            onProgressChanged(updated);
            setDialogState(() => dialogProgress = updated);
          },
          onPurchase: (kind) {
            final curStock = dialogProgress.stockOf(kind);
            if (dialogProgress.coins < kind.cost || curStock >= kind.maxStock) {
              return;
            }
            soundService.playUiTap();
            final updated = dialogProgress.copyWith(
              coins: dialogProgress.coins - kind.cost,
              supplies: {
                ...dialogProgress.supplies,
                kind: curStock + 1,
              },
            );
            onProgressChanged(updated);
            setDialogState(() => dialogProgress = updated);
          },
        );
      },
    ),
  );
}
