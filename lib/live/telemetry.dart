/// Consent-gated analytics facade. Never sends PII.
abstract class Telemetry {
  bool get isConfigured;

  /// Mirror of player analyticsConsent; events no-op when false.
  bool consentGranted = false;

  void setConsent(bool granted) => consentGranted = granted;

  void levelStart({
    required int level,
    required String mode,
  });

  void levelEnd({
    required int level,
    required String mode,
    required bool win,
    String? reason,
    int stars = 0,
    double timeSec = 0,
  });

  void modeStart(String mode);

  void adShown(String placement);
  void adReward(String placement);

  void iapStart(String productId);
  void iapSuccess(String productId);
  void iapFail(String productId, {String? reason});

  void tutorialStep(int step);
  void hintUsed({required int level});
  void assistOn({required bool enabled});
  void qualityTier(String tier);
  void sessionLength(int seconds);

  /// Test/harness: recorded event names when using [FakeTelemetry].
  List<String> get debugEvents => const [];
}

class NoOpTelemetry implements Telemetry {
  @override
  bool get isConfigured => false;

  @override
  bool consentGranted = false;

  @override
  void setConsent(bool granted) => consentGranted = granted;

  @override
  void levelStart({required int level, required String mode}) {}

  @override
  void levelEnd({
    required int level,
    required String mode,
    required bool win,
    String? reason,
    int stars = 0,
    double timeSec = 0,
  }) {}

  @override
  void modeStart(String mode) {}

  @override
  void adShown(String placement) {}

  @override
  void adReward(String placement) {}

  @override
  void iapStart(String productId) {}

  @override
  void iapSuccess(String productId) {}

  @override
  void iapFail(String productId, {String? reason}) {}

  @override
  void tutorialStep(int step) {}

  @override
  void hintUsed({required int level}) {}

  @override
  void assistOn({required bool enabled}) {}

  @override
  void qualityTier(String tier) {}

  @override
  void sessionLength(int seconds) {}

  @override
  List<String> get debugEvents => const [];
}

/// Records events only when [consentGranted] — for unit tests.
class FakeTelemetry implements Telemetry {
  @override
  bool get isConfigured => true;

  @override
  bool consentGranted = false;

  final List<String> _events = [];

  @override
  List<String> get debugEvents => List.unmodifiable(_events);

  @override
  void setConsent(bool granted) => consentGranted = granted;

  void _log(String name) {
    if (!consentGranted) return;
    _events.add(name);
  }

  @override
  void levelStart({required int level, required String mode}) =>
      _log('level_start');

  @override
  void levelEnd({
    required int level,
    required String mode,
    required bool win,
    String? reason,
    int stars = 0,
    double timeSec = 0,
  }) =>
      _log('level_end');

  @override
  void modeStart(String mode) => _log('mode_start');

  @override
  void adShown(String placement) => _log('ad_shown');

  @override
  void adReward(String placement) => _log('ad_reward');

  @override
  void iapStart(String productId) => _log('iap_start');

  @override
  void iapSuccess(String productId) => _log('iap_success');

  @override
  void iapFail(String productId, {String? reason}) => _log('iap_fail');

  @override
  void tutorialStep(int step) => _log('tutorial_step');

  @override
  void hintUsed({required int level}) => _log('hint_used');

  @override
  void assistOn({required bool enabled}) => _log('assist_on');

  @override
  void qualityTier(String tier) => _log('quality_tier');

  @override
  void sessionLength(int seconds) => _log('session_length');
}
