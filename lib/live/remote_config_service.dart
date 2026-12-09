import 'dart:convert';

/// Event banner payload from Remote Config JSON.
class EventBannerConfig {
  const EventBannerConfig({
    required this.title,
    required this.artKey,
    required this.target,
    this.enabled = true,
  });

  final String title;
  final String artKey;
  final String target;
  final bool enabled;

  static EventBannerConfig? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      final title = map['title'] as String?;
      final art = map['artKey'] as String? ?? map['art_key'] as String?;
      final target = map['target'] as String?;
      if (title == null || art == null || target == null) return null;
      return EventBannerConfig(
        title: title,
        artKey: art,
        target: target,
        enabled: map['enabled'] != false,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Remote Config facade with compiled-in defaults and safe timeouts.
abstract class RemoteConfigService {
  bool get isConfigured;

  /// Async fetch; must never throw to callers. Safe timeout internally.
  Future<void> fetchAndActivate({
    Duration timeout = const Duration(seconds: 3),
  });

  int intFor(String key, int fallback);
  double doubleFor(String key, double fallback);
  bool boolFor(String key, bool fallback);
  String stringFor(String key, String fallback);

  EventBannerConfig? get eventBanner;
  String get minAppVersion;
  bool featureEnabled(String flag, {bool defaultValue = false});

  /// Mission pool JSON override (empty ⇒ use compiled generator).
  String get missionPoolsJson;
}

/// Holds override map; used by no-op and after Firebase fetch.
class MemoryRemoteConfig implements RemoteConfigService {
  MemoryRemoteConfig([Map<String, Object?>? seed])
      : _values = {...?seed};

  final Map<String, Object?> _values;

  @override
  bool get isConfigured => true;

  void setAll(Map<String, Object?> values) => _values.addAll(values);

  @override
  Future<void> fetchAndActivate({
    Duration timeout = const Duration(seconds: 3),
  }) async {}

  @override
  int intFor(String key, int fallback) {
    final v = _values[key];
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? fallback;
    return fallback;
  }

  @override
  double doubleFor(String key, double fallback) {
    final v = _values[key];
    if (v is double) return v;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? fallback;
    return fallback;
  }

  @override
  bool boolFor(String key, bool fallback) {
    final v = _values[key];
    if (v is bool) return v;
    if (v is String) {
      if (v.toLowerCase() == 'true') return true;
      if (v.toLowerCase() == 'false') return false;
    }
    return fallback;
  }

  @override
  String stringFor(String key, String fallback) {
    final v = _values[key];
    if (v is String) return v;
    return fallback;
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

class NoOpRemoteConfig implements RemoteConfigService {
  @override
  bool get isConfigured => false;

  @override
  Future<void> fetchAndActivate({
    Duration timeout = const Duration(seconds: 3),
  }) async {}

  @override
  int intFor(String key, int fallback) => fallback;

  @override
  double doubleFor(String key, double fallback) => fallback;

  @override
  bool boolFor(String key, bool fallback) => fallback;

  @override
  String stringFor(String key, String fallback) => fallback;

  @override
  EventBannerConfig? get eventBanner => null;

  @override
  String get minAppVersion => '0.0.0';

  @override
  bool featureEnabled(String flag, {bool defaultValue = false}) =>
      defaultValue;

  @override
  String get missionPoolsJson => '';
}

/// Global handle EconomyConfig reads for overridable keys.
class RemoteOverrides {
  RemoteOverrides._();

  static RemoteConfigService active = NoOpRemoteConfig();

  static void bind(RemoteConfigService service) => active = service;
}
