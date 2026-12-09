import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../config/iap_products.dart';
import '../models/game_models.dart';
import 'iap_entitlements.dart';
import 'iap_store.dart';

/// High-level IAP: query prices, buy, restore, apply entitlements.
class IapService {
  IapService({
    this.testMode = false,
    IapStore? store,
  }) : _store = store ??
            (testMode || kIsWeb
                ? FakeIapStore()
                : _PluginIapStore());

  final bool testMode;
  final IapStore _store;

  IapPurchasePhase phase = IapPurchasePhase.idle;
  String? lastError;
  List<IapProductInfo> products = const [];

  Future<void> init() async {
    await _store.init();
    products = await _store.queryProducts();
  }

  IapProductInfo? product(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<PlayerProgress> buy(
    PlayerProgress progress,
    String productId,
  ) async {
    phase = IapPurchasePhase.pending;
    lastError = null;
    final result = await _store.buy(productId);
    switch (result.phase) {
      case IapBuyPhase.purchased:
        phase = IapPurchasePhase.purchased;
        return IapEntitlements.applyProduct(progress, productId);
      case IapBuyPhase.pending:
        phase = IapPurchasePhase.pending;
        return progress;
      case IapBuyPhase.canceled:
        phase = IapPurchasePhase.idle;
        return progress;
      case IapBuyPhase.error:
        phase = IapPurchasePhase.error;
        lastError = result.error ?? 'purchase_failed';
        return progress;
    }
  }

  Future<PlayerProgress> restore(PlayerProgress progress) async {
    phase = IapPurchasePhase.pending;
    final owned = await _store.restore();
    var next = progress;
    for (final id in owned) {
      next = IapEntitlements.applyProduct(next, id);
    }
    phase = IapPurchasePhase.restored;
    return next;
  }

  void dispose() => _store.dispose();
}

/// Real Play/App Store bridge via `in_app_purchase`.
class _PluginIapStore implements IapStore {
  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;
  final _pending = <String, Completer<IapBuyResult>>{};
  bool _available = false;

  @override
  Future<void> init() async {
    _available = await _iap.isAvailable();
    if (!_available) return;
    _sub = _iap.purchaseStream.listen(_onPurchases);
  }

  void _onPurchases(List<PurchaseDetails> purchases) {
    for (final p in purchases) {
      final completer = _pending.remove(p.productID);
      if (p.status == PurchaseStatus.pending) {
        completer?.complete(
          IapBuyResult(phase: IapBuyPhase.pending, productId: p.productID),
        );
        continue;
      }
      if (p.status == PurchaseStatus.error) {
        completer?.complete(
          IapBuyResult(
            phase: IapBuyPhase.error,
            productId: p.productID,
            error: p.error?.message,
          ),
        );
      } else if (p.status == PurchaseStatus.purchased ||
          p.status == PurchaseStatus.restored) {
        completer?.complete(
          IapBuyResult(phase: IapBuyPhase.purchased, productId: p.productID),
        );
      } else if (p.status == PurchaseStatus.canceled) {
        completer?.complete(
          IapBuyResult(phase: IapBuyPhase.canceled, productId: p.productID),
        );
      }
      if (p.pendingCompletePurchase) {
        unawaited(_iap.completePurchase(p));
      }
    }
  }

  @override
  Future<List<IapProductInfo>> queryProducts() async {
    if (!_available) {
      // Offline / desktop: placeholder prices so UI still works.
      return [
        for (final id in IapProducts.all)
          IapProductInfo(
            id: id,
            title: id,
            description: id,
            price: '—',
          ),
      ];
    }
    final response = await _iap.queryProductDetails(IapProducts.all);
    return [
      for (final d in response.productDetails)
        IapProductInfo(
          id: d.id,
          title: d.title,
          description: d.description,
          price: d.price,
        ),
    ];
  }

  @override
  Future<IapBuyResult> buy(String productId) async {
    if (!_available) {
      return IapBuyResult(
        phase: IapBuyPhase.error,
        productId: productId,
        error: 'store_unavailable',
      );
    }
    final response = await _iap.queryProductDetails({productId});
    if (response.productDetails.isEmpty) {
      return IapBuyResult(
        phase: IapBuyPhase.error,
        productId: productId,
        error: 'product_not_found',
      );
    }
    final completer = Completer<IapBuyResult>();
    _pending[productId] = completer;
    final param = PurchaseParam(productDetails: response.productDetails.first);
    final started = IapProducts.consumables.contains(productId)
        ? await _iap.buyConsumable(purchaseParam: param)
        : await _iap.buyNonConsumable(purchaseParam: param);
    if (!started) {
      _pending.remove(productId);
      return IapBuyResult(
        phase: IapBuyPhase.error,
        productId: productId,
        error: 'buy_failed',
      );
    }
    return completer.future.timeout(
      const Duration(minutes: 2),
      onTimeout: () => IapBuyResult(
        phase: IapBuyPhase.error,
        productId: productId,
        error: 'timeout',
      ),
    );
  }

  @override
  Future<List<String>> restore() async {
    if (!_available) return const [];
    await _iap.restorePurchases();
    // Entitlements arrive on purchaseStream; callers re-query progress.
    return IapProducts.nonConsumables.toList();
  }

  @override
  void dispose() {
    _sub?.cancel();
  }
}
