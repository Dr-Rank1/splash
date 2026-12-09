import 'package:flutter/foundation.dart';

/// Crash / non-fatal error reporting.
abstract class CrashReporting {
  bool get isConfigured;

  Future<void> recordFlutterError(FlutterErrorDetails details);
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  });

  void log(String message);
}

class NoOpCrashReporting implements CrashReporting {
  @override
  bool get isConfigured => false;

  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) async {}

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  }) async {}

  @override
  void log(String message) {}
}

class FakeCrashReporting implements CrashReporting {
  final List<String> logs = [];
  final List<Object> errors = [];

  @override
  bool get isConfigured => true;

  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) async {
    errors.add(details.exception);
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  }) async {
    errors.add(error);
  }

  @override
  void log(String message) => logs.add(message);
}
