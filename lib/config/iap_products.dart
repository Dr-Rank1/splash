/// Store product IDs for Splash! IAP (placeholders — replace before release).
class IapProducts {
  IapProducts._();

  static const String removeAds = 'splash_remove_ads';
  static const String starterPack = 'splash_starter_pack';
  static const String coinsSmall = 'splash_coins_small';
  static const String coinsMedium = 'splash_coins_medium';
  static const String coinsLarge = 'splash_coins_large';

  static const Set<String> nonConsumables = {removeAds, starterPack};
  static const Set<String> consumables = {coinsSmall, coinsMedium, coinsLarge};

  static const Set<String> all = {
    removeAds,
    starterPack,
    coinsSmall,
    coinsMedium,
    coinsLarge,
  };
}
