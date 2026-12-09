import 'package:flutter/widgets.dart';

/// Backend that loads and shows rewarded / interstitial / banner ads.
abstract class AdProvider {
  /// One-time SDK init. Safe to call multiple times.
  Future<void> initialize();

  Future<void> loadRewarded();
  Future<void> loadInterstitial();

  /// Returns true only when the user earned the reward.
  Future<bool> showRewarded();

  /// Returns true when an interstitial was shown to completion or skip.
  Future<bool> showInterstitial();

  /// Banner widget, or [SizedBox.shrink] when unavailable.
  Widget buildBanner();

  void dispose() {}
}

/// No-op provider used in [AdService.testMode] and unsupported platforms.
class NoopAdProvider implements AdProvider {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> loadRewarded() async {}

  @override
  Future<void> loadInterstitial() async {}

  @override
  Future<bool> showRewarded() async => false;

  @override
  Future<bool> showInterstitial() async => false;

  @override
  Widget buildBanner() => const SizedBox.shrink();

  @override
  void dispose() {}
}
