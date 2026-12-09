import 'package:firebase_remote_config/firebase_remote_config.dart';

import 'remote_config_service.dart';

/// Firebase Remote Config with compiled defaults + safe timeouts.
class FirebaseRemoteConfigService implements RemoteConfigService {
  FirebaseRemoteConfigService({FirebaseRemoteConfig? remoteConfig})
      : _rc = remoteConfig ?? FirebaseRemoteConfig.instance;

  final FirebaseRemoteConfig _rc;
  bool _ready = false;

  Future<void> initDefaults() async {
    try {
      await _rc.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 3),
          minimumFetchInterval: const Duration(hours: 1),
        ),
      );
      await _rc.setDefaults(const {
        'ad_interstitial_daily_cap': 8,
        'ad_interstitial_cooldown_sec': 120,
        'ad_free_coins_daily_cap': 5,
        'ad_free_coins_cooldown_sec': 180,
        'hint_coin_cost': 15,
        'rewarded_ad_coins': 25,
        'event_banner_json': '',
        'mission_pools_json': '',
        'force_update_min_version': '0.0.0',
        'ff_event_banner': false,
        'ff_cloud_save': true,
      });
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  @override
  bool get isConfigured => _ready;

  @override
  Future<void> fetchAndActivate({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    if (!_ready) return;
    try {
      await _rc.fetchAndActivate().timeout(timeout);
    } catch (_) {}
  }

  @override
  int intFor(String key, int fallback) {
    if (!_ready) return fallback;
    try {
      return _rc.getInt(key);
    } catch (_) {
      return fallback;
    }
  }

  @override
  double doubleFor(String key, double fallback) {
    if (!_ready) return fallback;
    try {
      return _rc.getDouble(key);
    } catch (_) {
      return fallback;
    }
  }

  @override
  bool boolFor(String key, bool fallback) {
    if (!_ready) return fallback;
    try {
      return _rc.getBool(key);
    } catch (_) {
      return fallback;
    }
  }

  @override
  String stringFor(String key, String fallback) {
    if (!_ready) return fallback;
    try {
      final v = _rc.getString(key);
      return v.isEmpty ? fallback : v;
    } catch (_) {
      return fallback;
    }
  }

  @override
  EventBannerConfig? get eventBanner =>
      EventBannerConfig.tryParse(stringFor('event_banner_json', ''));

  @override
  String get minAppVersion => stringFor('force_update_min_version', '0.0.0');

  @override
  bool featureEnabled(String flag, {bool defaultValue = false}) =>
      boolFor('ff_$flag', defaultValue);

  @override
  String get missionPoolsJson => stringFor('mission_pools_json', '');
}
