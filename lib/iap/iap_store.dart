import '../config/iap_products.dart';

/// Abstract store so tests can inject a fake.
abstract class IapStore {
  Future<void> init();
  Future<List<IapProductInfo>> queryProducts();
  Future<IapBuyResult> buy(String productId);
  Future<List<String>> restore();
  void dispose();
}

class IapProductInfo {
  const IapProductInfo({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
  });

  final String id;
  final String title;
  final String description;

  /// Localized price string from the store (e.g. "\$2.99").
  final String price;
}

class IapBuyResult {
  const IapBuyResult({
    required this.phase,
    this.productId,
    this.error,
  });

  final IapBuyPhase phase;
  final String? productId;
  final String? error;
}

enum IapBuyPhase { pending, purchased, error, canceled }

/// In-memory fake for unit tests.
class FakeIapStore implements IapStore {
  FakeIapStore({
    this.failProductIds = const {},
    Set<String>? ownedNonConsumables,
  }) : ownedNonConsumables = {...?ownedNonConsumables};

  final Set<String> failProductIds;
  final Set<String> ownedNonConsumables;
  final List<String> purchaseLog = [];
  IapBuyPhase lastPhase = IapBuyPhase.purchased;

  @override
  Future<void> init() async {}

  @override
  Future<List<IapProductInfo>> queryProducts() async {
    return [
      for (final id in IapProducts.all)
        IapProductInfo(
          id: id,
          title: id,
          description: id,
          price: switch (id) {
            IapProducts.removeAds => '\$3.99',
            IapProducts.starterPack => '\$4.99',
            IapProducts.coinsSmall => '\$0.99',
            IapProducts.coinsMedium => '\$2.99',
            IapProducts.coinsLarge => '\$6.99',
            _ => '\$0.99',
          },
        ),
    ];
  }

  @override
  Future<IapBuyResult> buy(String productId) async {
    purchaseLog.add(productId);
    if (failProductIds.contains(productId)) {
      lastPhase = IapBuyPhase.error;
      return IapBuyResult(
        phase: IapBuyPhase.error,
        productId: productId,
        error: 'store_error',
      );
    }
    if (IapProducts.nonConsumables.contains(productId)) {
      ownedNonConsumables.add(productId);
    }
    lastPhase = IapBuyPhase.purchased;
    return IapBuyResult(phase: IapBuyPhase.purchased, productId: productId);
  }

  @override
  Future<List<String>> restore() async => ownedNonConsumables.toList();

  @override
  void dispose() {}
}
