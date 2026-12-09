import 'package:flutter/material.dart';

import '../../data/cosmetic_catalog.dart';
import '../../data/economy_config.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../theme/app_theme.dart';
import '../../ui/ui.dart';
import '../../widgets/shop/scratch_prize.dart';
import 'shop_item_card.dart';

enum ShopRailTab { featured, boosts, cosmetics, coins, free }

enum CosmeticSubTab { hats, streams, pets, themes }

String offerTitle(BuildContext context, CosmeticOffer offer) {
  final l10n = context.l10n;
  return switch (offer.kind) {
    CosmeticKind.hat => l10n.hatTitle(offer.hat!),
    CosmeticKind.stream => l10n.streamTitle(offer.stream!),
    CosmeticKind.pet => l10n.petTitle(offer.pet!),
    CosmeticKind.theme => l10n.themeLabel(offer.theme!),
  };
}

/// Featured daily offers with countdown.
class ShopFeaturedTab extends StatelessWidget {
  const ShopFeaturedTab({
    super.key,
    required this.offers,
    required this.progress,
    required this.countdown,
    required this.onSelect,
  });

  final List<CosmeticOffer> offers;
  final PlayerProgress progress;
  final Duration countdown;
  final ValueChanged<CosmeticOffer> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final hh = countdown.inHours.remainder(24).toString().padLeft(2, '0');
    final mm = countdown.inMinutes.remainder(60).toString().padLeft(2, '0');
    final ss = countdown.inSeconds.remainder(60).toString().padLeft(2, '0');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.shopFeaturedTitle, style: t.title.copyWith(color: t.ink)),
        Text(
          l10n.shopFeaturedCountdown('$hh:$mm:$ss'),
          style: t.caption.copyWith(color: t.inkSoft),
        ),
        SizedBox(height: t.space3),
        Expanded(
          child: Row(
            children: [
              for (var i = 0; i < offers.length; i++) ...[
                if (i > 0) SizedBox(width: t.space2),
                Expanded(
                  child: ShopItemCard(
                    offer: offers[i],
                    title: offerTitle(context, offers[i]),
                    owned: CosmeticCatalog.isOwned(progress, offers[i]),
                    equipped: CosmeticCatalog.isEquipped(progress, offers[i]),
                    showNew: _isNewCatalog(offers[i]),
                    onTap: () => onSelect(offers[i]),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

bool _isNewCatalog(CosmeticOffer o) => const {
      'cowboy',
      'party',
      'snorkel',
      'flower',
      'lava',
      'mint',
      'neon',
      'penguin',
      'otter',
      'pigeon',
      'coral',
      'noir',
    }.contains(o.id);

/// Boosts: four supplies with stock/cap bars.
class ShopBoostsTab extends StatelessWidget {
  const ShopBoostsTab({
    super.key,
    required this.progress,
    required this.onPurchase,
  });

  final PlayerProgress progress;
  final ValueChanged<SupplyKind> onPurchase;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return ListView(
      children: [
        Text(l10n.shopBoostsTitle, style: t.title.copyWith(color: t.ink)),
        SizedBox(height: t.space3),
        for (final kind in SupplyKind.values)
          _SupplyRow(
            kind: kind,
            stock: progress.stockOf(kind),
            coins: progress.coins,
            onPurchase: onPurchase,
          ),
      ],
    );
  }
}

class _SupplyRow extends StatelessWidget {
  const _SupplyRow({
    required this.kind,
    required this.stock,
    required this.coins,
    required this.onPurchase,
  });

  final SupplyKind kind;
  final int stock;
  final int coins;
  final ValueChanged<SupplyKind> onPurchase;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final full = stock >= kind.maxStock;
    final canAfford = coins >= kind.cost;
    return Padding(
      padding: EdgeInsets.only(bottom: t.space2),
      child: GlassCard(
        child: Row(
          children: [
            Icon(Icons.bolt_rounded, color: t.azure),
            SizedBox(width: t.space2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.supplyTitle(kind),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.label,
                  ),
                  Text(
                    l10n.supplyDesc(kind),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.caption,
                  ),
                  SizedBox(height: t.space1),
                  FancyProgressBar(
                    value: kind.maxStock == 0 ? 0 : stock / kind.maxStock,
                  ),
                  Text(
                    l10n.stockCount(stock, kind.maxStock),
                    style: t.caption,
                  ),
                ],
              ),
            ),
            SizedBox(width: t.space2),
            SplashButton(
              onPressed: (!canAfford || full) ? null : () => onPurchase(kind),
              size: SplashButtonSize.s,
              child: Text(full ? l10n.full : '${kind.cost}'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cosmetics grid with Hats/Streams/Pets/Themes sub-tabs.
class ShopCosmeticsTab extends StatelessWidget {
  const ShopCosmeticsTab({
    super.key,
    required this.progress,
    required this.subTab,
    required this.onSubTab,
    required this.onSelect,
  });

  final PlayerProgress progress;
  final CosmeticSubTab subTab;
  final ValueChanged<CosmeticSubTab> onSubTab;
  final ValueChanged<CosmeticOffer> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final offers = switch (subTab) {
      CosmeticSubTab.hats => CharacterHat.values
          .where((h) => h.cost > 0 || h == CharacterHat.stageDefault)
          .map((h) => CosmeticOffer(
                kind: CosmeticKind.hat,
                id: h.id,
                rarity: CosmeticCatalog.rarityForHat(h),
                hat: h,
              )),
      CosmeticSubTab.streams => StreamStyle.values.map((s) => CosmeticOffer(
            kind: CosmeticKind.stream,
            id: s.id,
            rarity: CosmeticCatalog.rarityForStream(s),
            stream: s,
          )),
      CosmeticSubTab.pets => CompanionPet.values.map((p) => CosmeticOffer(
            kind: CosmeticKind.pet,
            id: p.id,
            rarity: CosmeticCatalog.rarityForPet(p),
            pet: p,
          )),
      CosmeticSubTab.themes => BathroomTheme.values.map((th) => CosmeticOffer(
            kind: CosmeticKind.theme,
            id: th.id,
            rarity: CosmeticCatalog.rarityForTheme(th),
            theme: th,
          )),
    }.toList();

    return Column(
      children: [
        SegmentedTabs(
          labels: [
            l10n.wardrobeHats,
            l10n.wardrobeStreams,
            l10n.wardrobePets,
            l10n.shopThemesTab,
          ],
          index: subTab.index,
          onChanged: (i) => onSubTab(CosmeticSubTab.values[i]),
        ),
        SizedBox(height: t.space2),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SpacedGridDelegate(),
            itemCount: offers.length,
            itemBuilder: (context, i) {
              final o = offers[i];
              return ShopItemCard(
                offer: o,
                title: offerTitle(context, o),
                owned: CosmeticCatalog.isOwned(progress, o),
                equipped: CosmeticCatalog.isEquipped(progress, o),
                showNew: _isNewCatalog(o) && !CosmeticCatalog.isOwned(progress, o),
                onTap: () => onSelect(o),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Compact 2-column grid delegate for shop cards.
class SpacedGridDelegate extends SliverGridDelegateWithFixedCrossAxisCount {
  const SpacedGridDelegate()
      : super(
          crossAxisCount: 2,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.95,
        );
}

/// Free tab: rewarded coins + daily scratch entry.
class ShopFreeTab extends StatelessWidget {
  const ShopFreeTab({
    super.key,
    required this.hasFreeScratch,
    required this.onRewardedCoins,
    required this.onOpenScratch,
  });

  final bool hasFreeScratch;
  final VoidCallback? onRewardedCoins;
  final VoidCallback onOpenScratch;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return ListView(
      children: [
        Text(l10n.shopFreeTitle, style: t.title.copyWith(color: t.ink)),
        SizedBox(height: t.space3),
        if (onRewardedCoins != null)
          GlassCard(
            onTap: onRewardedCoins,
            child: Row(
              children: [
                Icon(Icons.ondemand_video_rounded, color: t.azure),
                SizedBox(width: t.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.rewardCoins25Title, style: t.label),
                      Text(
                        l10n.shopRewardedCoinsHint(EconomyConfig.rewardedAdCoins),
                        style: t.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        SizedBox(height: t.space3),
        GlassCard(
          onTap: onOpenScratch,
          child: Row(
            children: [
              Icon(Icons.confirmation_number_rounded, color: t.goldDeep),
              SizedBox(width: t.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasFreeScratch
                          ? l10n.scratchFreeDaily
                          : l10n.scratchDailyClaimed,
                      style: t.label,
                    ),
                    Text(l10n.scratchRubFoil, style: t.caption),
                  ],
                ),
              ),
              if (hasFreeScratch)
                SplashBadge(label: l10n.shopNewBadge, kind: SplashBadgeKind.legendary),
            ],
          ),
        ),
      ],
    );
  }
}

// Re-export for Free scratch dialog consumers.
typedef ShopScratchPrize = ScratchPrizeKind;
