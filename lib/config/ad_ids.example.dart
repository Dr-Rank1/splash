/// Placeholder ad unit / app IDs for Splash!
///
/// Copy to `ad_ids.dart` (gitignored) and replace with real dashboard values
/// before a store release. Never commit real IDs.
///
/// Debug / profile builds use Google/Unity test IDs via [AdIds.useTestIds].
class AdIds {
  AdIds._();

  /// When true (debug/profile), providers must use platform test creatives.
  static const bool useTestIds = true;

  // --- Unity ---
  static const String unityAndroidGameId = 'UNITY_ANDROID_GAME_ID';
  static const String unityIosGameId = 'UNITY_IOS_GAME_ID';
  static const String unityRewardedAndroid = 'Rewarded_Android';
  static const String unityRewardedIos = 'Rewarded_iOS';
  static const String unityInterstitialAndroid = 'Interstitial_Android';
  static const String unityInterstitialIos = 'Interstitial_iOS';
  static const String unityBannerAndroid = 'Banner_Android';
  static const String unityBannerIos = 'Banner_iOS';

  // --- AdMob (AndroidManifest APPLICATION_ID must match; sample until live) ---
  static const String admobAndroidAppId =
      'ca-app-pub-3940256099942544~3347511713'; // Google sample App ID
  static const String admobIosAppId =
      'ca-app-pub-3940256099942544~1458002511'; // Google sample App ID
  static const String admobRewardedAndroid =
      'ca-app-pub-3940256099942544/5224354917'; // Google sample rewarded
  static const String admobRewardedIos =
      'ca-app-pub-3940256099942544/1712485313';
  static const String admobInterstitialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const String admobInterstitialIos =
      'ca-app-pub-3940256099942544/4411468910';
  static const String admobBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String admobBannerIos =
      'ca-app-pub-3940256099942544/2934735716';
}
