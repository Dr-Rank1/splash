import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'crash_reporting.dart';

class FirebaseCrashReporting implements CrashReporting {
  FirebaseCrashReporting({FirebaseCrashlytics? crashlytics})
      : _crash = crashlytics ?? FirebaseCrashlytics.instance;

  final FirebaseCrashlytics _crash;

  @override
  bool get isConfigured => true;

  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) async {
    try {
      await _crash.recordFlutterFatalError(details);
    } catch (_) {}
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  }) async {
    try {
      await _crash.recordError(error, stack, fatal: fatal);
    } catch (_) {}
  }

  @override
  void log(String message) {
    try {
      _crash.log(message);
    } catch (_) {}
  }
}
