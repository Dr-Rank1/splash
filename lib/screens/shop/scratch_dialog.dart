import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:scratcher/scratcher.dart';
import 'package:toastification/toastification.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../services/ad_service.dart';
import '../../services/sound_service.dart';
import '../../ui/ui.dart';
import '../../widgets/shop/scratch_prize.dart';

/// Daily scratch ticket dialog (free once / day, optional rewarded unlock).
class ShopScratchDialog extends StatefulWidget {
  const ShopScratchDialog({
    super.key,
    required this.progress,
    required this.onClaim,
    required this.soundService,
    this.adService,
  });

  final PlayerProgress progress;
  final void Function(ScratchPrizeKind prize, PlayerProgress updated) onClaim;
  final SoundService soundService;
  final AdService? adService;

  @override
  State<ShopScratchDialog> createState() => _ShopScratchDialogState();
}

class _ShopScratchDialogState extends State<ShopScratchDialog> {
  final _key = GlobalKey<ScratcherState>();
  final _rng = math.Random();
  late ScratchPrizeKind _prize;
  bool _claimed = false;
  int _adCredits = 0;

  @override
  void initState() {
    super.initState();
    _prize = _roll();
  }

  ScratchPrizeKind _roll() {
    final roll = _rng.nextInt(100);
    if (roll < 30) return ScratchPrizeKind.coins20;
    if (roll < 52) return ScratchPrizeKind.coins35;
    if (roll < 64) return ScratchPrizeKind.jackpotCoins50;
    if (roll < 76) return ScratchPrizeKind.extraTimePack;
    if (roll < 88) return ScratchPrizeKind.steadyHandPack;
    return ScratchPrizeKind.reserveTankPack;
  }

  String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month}-${n.day}';
  }

  void _claim() {
    if (_claimed) return;
    _claimed = true;
    final nextSupplies = {...widget.progress.supplies};
    final supply = _prize.bonusSupply;
    if (supply != null) {
      final cur = nextSupplies[supply] ?? 0;
      nextSupplies[supply] = (cur + 1).clamp(0, supply.maxStock);
    }
    widget.soundService.handleEngineEvent(EngineEvent.coinPickup);
    final updated = widget.progress.copyWith(
      coins: widget.progress.coins + _prize.bonusCoins,
      supplies: nextSupplies,
      dailyScratchDate: _today(),
    );
    widget.onClaim(_prize, updated);
    if (!widget.soundService.testMode && mounted) {
      toastification.show(
        context: context,
        type: ToastificationType.success,
        style: ToastificationStyle.minimal,
        title: Text(context.l10n.scratchTicketScratched),
        description: Text(scratchPrizeLabel(_prize, context.l10n)),
        autoCloseDuration: const Duration(seconds: 2),
      );
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final free = widget.progress.dailyScratchDate != _today() || _adCredits > 0;
    return Dialog(
      backgroundColor: t.surface,
      child: Padding(
        padding: EdgeInsets.all(t.space4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.scratchFreeDaily, style: t.title),
            SizedBox(height: t.space3),
            if (!free)
              Text(l10n.scratchComeBack, style: t.body)
            else
              Scratcher(
                key: _key,
                brushSize: 28,
                threshold: 45,
                color: const Color(0xFF94A3B8),
                onThreshold: _claim,
                child: Container(
                  width: 220,
                  height: 120,
                  alignment: Alignment.center,
                  color: t.canvas,
                  child: Text(
                    _claimed
                        ? scratchPrizeLabel(_prize, l10n)
                        : l10n.scratchRubFoil,
                    textAlign: TextAlign.center,
                    style: t.label,
                  ),
                ),
              ),
            if (!free && widget.adService != null) ...[
              SizedBox(height: t.space3),
              SplashButton(
                onPressed: () async {
                  final ok = await widget.adService!.showRewardedAd();
                  if (!ok || !mounted) return;
                  setState(() {
                    _adCredits++;
                    _claimed = false;
                    _prize = _roll();
                  });
                },
                child: Text(l10n.scratchNewTicket),
              ),
            ],
            SizedBox(height: t.space2),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.close),
            ),
          ],
        ),
      ),
    );
  }
}
