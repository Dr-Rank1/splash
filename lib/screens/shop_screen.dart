import 'dart:async';

import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';

import '../data/cosmetic_catalog.dart';
import '../data/economy_config.dart';
import '../iap/iap_entitlements.dart';
import '../iap/iap_service.dart';
import '../l10n/l10n_ext.dart';
import '../models/game_models.dart';
import '../services/ad_service.dart';
import '../services/sound_service.dart';
import '../ui/ui.dart';
import 'shop/cosmetic_preview.dart';
import 'shop/scratch_dialog.dart';
import 'shop/shop_coins_tab.dart';
import 'shop/shop_tabs.dart';

/// Full-screen Shop with left rail tabs and live cosmetic preview.
class ShopScreen extends StatefulWidget {
  const ShopScreen({
    super.key,
    required this.progress,
    required this.onProgressChanged,
    required this.soundService,
    this.adService,
    this.iapService,
    this.initialTab = ShopRailTab.featured,
    this.showIapTab = true,
  });

  final PlayerProgress progress;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final SoundService soundService;
  final AdService? adService;
  final IapService? iapService;
  final ShopRailTab initialTab;

  /// Coins / IAP tab (on by default).
  final bool showIapTab;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late PlayerProgress _progress;
  late ShopRailTab _tab;
  CosmeticSubTab _cosmeticSub = CosmeticSubTab.hats;
  CosmeticOffer? _selected;
  late List<CosmeticOffer> _featured;
  late DateTime _rollover;
  Timer? _tick;
  Duration _countdown = Duration.zero;
  late final IapService _iap;

  @override
  void initState() {
    super.initState();
    _progress = widget.progress;
    _tab = widget.initialTab;
    _iap = widget.iapService ?? IapService(testMode: widget.adService?.testMode ?? false);
    unawaited(_iap.init().then((_) {
      if (mounted) setState(() {});
    }));
    // Stamp starter-pack offer window after stage 6.
    if (_progress.highestUnlockedLevel >=
            EconomyConfig.starterPackOfferAfterStage &&
        _progress.starterPackOfferedAtMs == null &&
        !_progress.starterPackPurchased) {
      _progress = _progress.copyWith(
        starterPackOfferedAtMs: DateTime.now().millisecondsSinceEpoch,
      );
      widget.onProgressChanged(_progress);
    }
    _refreshFeatured();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _updateCountdown());
  }

  @override
  void didUpdateWidget(covariant ShopScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _progress = widget.progress;
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    if (widget.iapService == null) _iap.dispose();
    super.dispose();
  }

  Future<void> _buyIap(String productId) async {
    final next = await _iap.buy(_progress, productId);
    if (!mounted) return;
    if (_iap.phase == IapPurchasePhase.purchased) {
      widget.soundService.handleEngineEvent(EngineEvent.coinPickup);
      _commit(next);
    } else {
      setState(() {});
    }
  }

  Future<void> _restoreIap() async {
    final next = await _iap.restore(_progress);
    if (!mounted) return;
    _commit(next);
    SplashToast.show(context, title: context.l10n.purchasesRestored);
  }

  void _refreshFeatured() {
    final now = DateTime.now();
    _featured = CosmeticCatalog.featuredForDate(now);
    _rollover = CosmeticCatalog.nextFeaturedRollover(now);
    _updateCountdown();
  }

  void _updateCountdown() {
    final left = _rollover.difference(DateTime.now());
    if (left.isNegative) {
      setState(_refreshFeatured);
      return;
    }
    setState(() => _countdown = left);
  }

  void _commit(PlayerProgress next) {
    widget.soundService.playUiTap();
    widget.onProgressChanged(next);
    setState(() => _progress = next);
  }

  void _select(CosmeticOffer offer) => setState(() => _selected = offer);

  void _buyOrEquip() {
    final offer = _selected;
    if (offer == null) return;
    if (!CosmeticCatalog.isOwned(_progress, offer) &&
        _progress.coins < offer.cost) {
      setState(() => _tab = ShopRailTab.free);
      return;
    }
    final next = CosmeticCatalog.purchaseOrEquip(_progress, offer);
    if (next != null) _commit(next);
  }

  Future<void> _pickDye() async {
    final picked = await showColorPickerDialog(
      context,
      Color(_progress.customStreamColorValue),
      pickersEnabled: const <ColorPickerType, bool>{
        ColorPickerType.wheel: true,
        ColorPickerType.primary: true,
        ColorPickerType.accent: true,
      },
      enableShadesSelection: true,
      title: Text(context.l10n.pickCustomStreamColor),
    );
    _commit(_progress.copyWith(
      equippedStream: StreamStyle.custom,
      unlockedStreams: {..._progress.unlockedStreams, StreamStyle.custom},
      customStreamColorValue: picked.toARGB32(),
    ));
  }

  Future<void> _rewardedCoins() async {
    final ad = widget.adService;
    if (ad == null) return;
    final result = await ad.showFreeCoinsAd(_progress);
    if (!mounted) return;
    if (!result.earned) {
      SplashToast.show(
        context,
        title: result.userMessage ?? AdService.noAdMessage,
      );
      return;
    }
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    final count = _progress.freeCoinsDayKey == today
        ? _progress.freeCoinsAdsToday
        : 0;
    widget.soundService.handleEngineEvent(EngineEvent.coinPickup);
    _commit(_progress.copyWith(
      coins: _progress.coins + EconomyConfig.rewardedAdCoins,
      freeCoinsAdsToday: count + 1,
      freeCoinsDayKey: today,
      lastFreeCoinsAtMs: now.millisecondsSinceEpoch,
    ));
  }

  Future<void> _openScratch() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => ShopScratchDialog(
        progress: _progress,
        adService: widget.adService,
        soundService: widget.soundService,
        onClaim: (prize, updated) {
          widget.onProgressChanged(updated);
          setState(() => _progress = updated);
        },
      ),
    );
    if (mounted) setState(() {});
  }

  void _buySupply(SupplyKind kind) {
    final stock = _progress.stockOf(kind);
    if (_progress.coins < kind.cost || stock >= kind.maxStock) return;
    _commit(_progress.copyWith(
      coins: _progress.coins - kind.cost,
      supplies: {..._progress.supplies, kind: stock + 1},
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final wide = MediaQuery.sizeOf(context).width >= 700;
    final owned = _selected != null &&
        CosmeticCatalog.isOwned(_progress, _selected!);
    final canBuy = _selected != null && _progress.coins >= _selected!.cost;
    final actionLabel = _selected == null
        ? l10n.shopSelectItem
        : owned
            ? (CosmeticCatalog.isEquipped(_progress, _selected!)
                ? l10n.shopEquipped
                : l10n.shopEquip)
            : canBuy
                ? l10n.shopBuy
                : l10n.shopGetCoins;

    final rail = _ShopRail(
      tab: _tab,
      showIap: widget.showIapTab,
      freeDot: _progress.dailyScratchDate != _todayKey(),
      onSelect: (tab) => setState(() => _tab = tab),
    );

    final selectedId = _selected?.id;
    final body = switch (_tab) {
      ShopRailTab.featured => ShopFeaturedTab(
          offers: _featured,
          progress: _progress,
          countdown: _countdown,
          selectedId: selectedId,
          onSelect: _select,
        ),
      ShopRailTab.boosts => ShopBoostsTab(
          progress: _progress,
          onPurchase: _buySupply,
        ),
      ShopRailTab.cosmetics => ShopCosmeticsTab(
          progress: _progress,
          subTab: _cosmeticSub,
          selectedId: selectedId,
          onSubTab: (s) => setState(() => _cosmeticSub = s),
          onSelect: _select,
        ),
      ShopRailTab.coins => ShopCoinsTab(
          progress: _progress,
          iap: _iap,
          onBuy: _buyIap,
          onRestore: _restoreIap,
        ),
      ShopRailTab.free => ShopFreeTab(
          hasFreeScratch: _progress.dailyScratchDate != _todayKey(),
          onRewardedCoins:
              widget.adService != null ? () => _rewardedCoins() : null,
          onOpenScratch: _openScratch,
        ),
    };

    final short = MediaQuery.sizeOf(context).height < 440;
    final iconSize = short ? 40.0 : 48.0;

    final previewPane = GlassCard(
      opaque: true,
      padding: EdgeInsets.all(short ? t.space2 : t.space3),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(t.radiusSm),
              child: CosmeticPreview(
                progress: _progress,
                offer: _selected,
                reducedMotion: _progress.reducedMotion,
              ),
            ),
          ),
          if (_selected?.stream == StreamStyle.custom ||
              _progress.equippedStream == StreamStyle.custom) ...[
            SizedBox(height: t.space1),
            TextButton(
              onPressed: _pickDye,
              child: Text(l10n.customizeDyeColor),
            ),
          ],
          SizedBox(height: t.space2),
          SplashButton(
            onPressed: _selected == null ? null : _buyOrEquip,
            expanded: true,
            size: short ? SplashButtonSize.m : SplashButtonSize.l,
            variant: SplashButtonVariant.primary,
            child: Text(actionLabel),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: t.canvas,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(short ? t.space2 : t.space3),
          child: Column(
            children: [
              Row(
                children: [
                  SplashIconButton(
                    icon: Icons.arrow_back_rounded,
                    size: iconSize,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  SizedBox(width: t.space2),
                  Text(
                    l10n.shop,
                    style: (short ? t.title : t.h2).copyWith(color: t.ink),
                  ),
                  const Spacer(),
                  CurrencyPill(coins: _progress.coins),
                ],
              ),
              SizedBox(height: short ? t.space2 : t.space3),
              Expanded(
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: short ? 108 : 128,
                            child: rail,
                          ),
                          SizedBox(width: t.space2),
                          Expanded(flex: 5, child: body),
                          SizedBox(width: t.space2),
                          Expanded(flex: short ? 3 : 4, child: previewPane),
                        ],
                      )
                    : Column(
                        children: [
                          SizedBox(height: short ? 44 : 48, child: rail),
                          SizedBox(height: t.space2),
                          Expanded(flex: short ? 5 : 3, child: body),
                          SizedBox(height: t.space2),
                          Expanded(flex: short ? 4 : 2, child: previewPane),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }
}

class _ShopRail extends StatelessWidget {
  const _ShopRail({
    required this.tab,
    required this.showIap,
    required this.freeDot,
    required this.onSelect,
  });

  final ShopRailTab tab;
  final bool showIap;
  final bool freeDot;
  final ValueChanged<ShopRailTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final items = <(ShopRailTab, String, IconData)>[
      (ShopRailTab.featured, l10n.shopTabFeatured, Icons.star_rounded),
      (ShopRailTab.boosts, l10n.shopTabBoosts, Icons.bolt_rounded),
      (ShopRailTab.cosmetics, l10n.shopTabCosmetics, Icons.checkroom_rounded),
      if (showIap) (ShopRailTab.coins, l10n.shopTabCoins, Icons.shopping_cart),
      (ShopRailTab.free, l10n.shopTabFree, Icons.card_giftcard_rounded),
    ];

    final horizontal = MediaQuery.sizeOf(context).width < 700;
    final children = [
      for (final item in items)
        _RailChip(
          label: item.$2,
          icon: item.$3,
          active: tab == item.$1,
          dot: item.$1 == ShopRailTab.free && freeDot,
          shrinkWrap: horizontal,
          onTap: () => onSelect(item.$1),
        ),
    ];

    if (horizontal) {
      return ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final c in children)
            Padding(
              padding: EdgeInsets.only(right: t.space2),
              child: c,
            ),
        ],
      );
    }
    return ListView(children: children);
  }
}

class _RailChip extends StatelessWidget {
  const _RailChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.dot,
    required this.onTap,
    this.shrinkWrap = false,
  });

  final String label;
  final IconData icon;
  final bool active;
  final bool dot;
  final bool shrinkWrap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final labelText = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: t.label.copyWith(
        color: active ? Colors.white : t.ink,
        fontSize: 12,
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: t.space2, right: t.space1),
      child: Material(
        color: active ? t.azure : t.glass,
        borderRadius: BorderRadius.circular(t.radiusMd),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(t.radiusMd),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: t.space2,
              vertical: t.space2 + 2,
            ),
            child: Row(
              mainAxisSize: shrinkWrap ? MainAxisSize.min : MainAxisSize.max,
              children: [
                Icon(icon, size: 18, color: active ? Colors.white : t.ink),
                SizedBox(width: t.space2),
                if (shrinkWrap) labelText else Flexible(child: labelText),
                if (dot) ...[
                  SizedBox(width: t.space1),
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: active ? Colors.white : t.gold,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
