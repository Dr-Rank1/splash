import 'package:firebase_analytics/firebase_analytics.dart';

import 'telemetry.dart';

/// Firebase Analytics behind consent gate (no PII params).
class FirebaseTelemetry implements Telemetry {
  FirebaseTelemetry({FirebaseAnalytics? analytics})
      : _analytics = analytics ?? FirebaseAnalytics.instance;

  final FirebaseAnalytics _analytics;

  @override
  bool get isConfigured => true;

  @override
  bool consentGranted = false;

  @override
  void setConsent(bool granted) => consentGranted = granted;

  Future<void> _log(String name, [Map<String, Object>? params]) async {
    if (!consentGranted) return;
    try {
      await _analytics.logEvent(name: name, parameters: params);
    } catch (_) {}
  }

  @override
  void levelStart({required int level, required String mode}) {
    _log('level_start', {'level': level, 'mode': mode});
  }

  @override
  void levelEnd({
    required int level,
    required String mode,
    required bool win,
    String? reason,
    int stars = 0,
    double timeSec = 0,
  }) {
    _log('level_end', {
      'level': level,
      'mode': mode,
      'win': win ? 1 : 0,
      'stars': stars,
      'time_sec': timeSec.round(),
      'reason': ?reason,
    });
  }

  @override
  void modeStart(String mode) => _log('mode_start', {'mode': mode});

  @override
  void adShown(String placement) =>
      _log('ad_shown', {'placement': placement});

  @override
  void adReward(String placement) =>
      _log('ad_reward', {'placement': placement});

  @override
  void iapStart(String productId) =>
      _log('iap_start', {'product': productId});

  @override
  void iapSuccess(String productId) =>
      _log('iap_success', {'product': productId});

  @override
  void iapFail(String productId, {String? reason}) => _log('iap_fail', {
        'product': productId,
        'reason': ?reason,
      });

  @override
  void tutorialStep(int step) => _log('tutorial_step', {'step': step});

  @override
  void hintUsed({required int level}) =>
      _log('hint_used', {'level': level});

  @override
  void assistOn({required bool enabled}) =>
      _log('assist_on', {'enabled': enabled ? 1 : 0});

  @override
  void qualityTier(String tier) => _log('quality_tier', {'tier': tier});

  @override
  void sessionLength(int seconds) =>
      _log('session_length', {'seconds': seconds});

  @override
  List<String> get debugEvents => const [];
}
