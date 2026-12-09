import 'package:flutter/material.dart';

import '../../config/iap_products.dart';
import '../../data/economy_config.dart';
import '../../iap/iap_entitlements.dart';
import '../../iap/iap_service.dart';
import '../../models/game_models.dart';
import '../../l10n/l10n_ext.dart';
import '../../ui/ui.dart';

/// IAP offers: Remove Ads, Starter Pack, coin packs.
class ShopCoinsTab extends StatelessWidget {
  const ShopCoinsTab({
    super.key,
    required this.progress,
    required this.iap,
    required this.onBuy,
    required this.onRestore,
  });

  final PlayerProgress progress;
  final IapService iap;
  final Future<void> Function(String productId) onBuy;
  final Future<void> Function() onRestore;

  String _price(String id) => iap.product(id)?.price ?? '—';

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final starterVisible =
        IapEntitlements.starterPackOfferVisible(progress);
    final remainMs = IapEntitlements.starterPackRemainingMs(progress);
    final remainH = (remainMs / (1000 * 60 * 60)).floor();
    final remainM = ((remainMs / (1000 * 60)) % 60).floor();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.shopCoinsOffersTitle,
              style: t.title.copyWith(color: t.ink)),
          Text(
            l10n.shopPricesLocalHint,
            style: t.caption.copyWith(color: t.inkSoft),
          ),
          SizedBox(height: t.space3),
          if (starterVisible) ...[
            GlassCard(
              opaque: true,
              padding: EdgeInsets.all(t.space3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(l10n.shopStarterPack,
                          style: t.label.copyWith(color: t.ink)),
                      const Spacer(),
                      SplashBadge(
                        label: l10n.shopOfferTimeLeft(remainH, remainM),
                        kind: SplashBadgeKind.rare,
                      ),
                    ],
                  ),
                  SizedBox(height: t.space1),
                  Text(
                    l10n.shopStarterPackBody(
                      EconomyConfig.starterPackCoins,
                      _price(IapProducts.starterPack),
                    ),
                    style: t.caption.copyWith(color: t.inkSoft),
                  ),
                  SizedBox(height: t.space2),
                  SplashButton(
                    key: const ValueKey('iap_starter'),
                    onPressed: progress.starterPackPurchased
                        ? null
                        : () => onBuy(IapProducts.starterPack),
                    child: Text(
                      progress.starterPackPurchased
                          ? l10n.shopOwned
                          : l10n.shopBuyStarterPack,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: t.space2),
          ],
          _OfferTile(
            title: progress.removeAds ? l10n.shopAdsRemoved : l10n.shopRemoveAds,
            subtitle: l10n.shopRemoveAdsBody(_price(IapProducts.removeAds)),
            enabled: !progress.removeAds,
            onPressed: () => onBuy(IapProducts.removeAds),
            buttonKey: 'iap_remove_ads',
          ),
          SizedBox(height: t.space2),
          _OfferTile(
            title: l10n.shopCoinPackTitle(EconomyConfig.iapCoinsSmall),
            subtitle: _price(IapProducts.coinsSmall),
            onPressed: () => onBuy(IapProducts.coinsSmall),
            buttonKey: 'iap_coins_small',
          ),
          SizedBox(height: t.space2),
          _OfferTile(
            title: l10n.shopCoinPackTitle(EconomyConfig.iapCoinsMedium),
            subtitle: _price(IapProducts.coinsMedium),
            onPressed: () => onBuy(IapProducts.coinsMedium),
            buttonKey: 'iap_coins_medium',
          ),
          SizedBox(height: t.space2),
          _OfferTile(
            title: l10n.shopCoinPackTitle(EconomyConfig.iapCoinsLarge),
            subtitle: _price(IapProducts.coinsLarge),
            onPressed: () => onBuy(IapProducts.coinsLarge),
            buttonKey: 'iap_coins_large',
          ),
          SizedBox(height: t.space3),
          SplashButton(
            variant: SplashButtonVariant.secondary,
            onPressed: onRestore,
            child: Text(l10n.restorePurchases),
          ),
          if (iap.phase == IapPurchasePhase.pending)
            Padding(
              padding: EdgeInsets.only(top: t.space2),
              child: Text(l10n.purchasePending,
                  style: t.caption.copyWith(color: t.inkSoft)),
            ),
          if (iap.phase == IapPurchasePhase.error && iap.lastError != null)
            Padding(
              padding: EdgeInsets.only(top: t.space2),
              child: Text(
                l10n.purchaseFailed(iap.lastError!),
                style: t.caption.copyWith(color: t.coral),
              ),
            ),
        ],
      ),
    );
  }
}

class _OfferTile extends StatelessWidget {
  const _OfferTile({
    required this.title,
    required this.subtitle,
    required this.onPressed,
    required this.buttonKey,
    this.enabled = true,
  });

  final String title;
  final String subtitle;
  final VoidCallback onPressed;
  final String buttonKey;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return GlassCard(
      opaque: true,
      padding: EdgeInsets.all(t.space3),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: t.label.copyWith(color: t.ink)),
                Text(subtitle, style: t.caption.copyWith(color: t.inkSoft)),
              ],
            ),
          ),
          SplashButton(
            key: ValueKey(buttonKey),
            size: SplashButtonSize.s,
            onPressed: enabled ? onPressed : null,
            child: Text(enabled ? l10n.shopBuy : l10n.shopOwned),
          ),
        ],
      ),
    );
  }
}
