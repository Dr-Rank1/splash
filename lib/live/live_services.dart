import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'auth_service.dart';
import 'cloud_save.dart';
import 'crash_reporting.dart';
import 'firebase_auth_service.dart';
import 'firebase_crash_reporting.dart';
import 'firebase_remote_config.dart';
import 'firebase_telemetry.dart';
import 'firestore_cloud_save.dart';
import 'games_services_leaderboards.dart';
import 'leaderboards.dart';
import 'progress_sync.dart';
import 'remote_config_service.dart';
import 'telemetry.dart';

/// Bundle of optional live backends. Starts as no-ops; [bootstrap] may upgrade.
class LiveServices {
  LiveServices({
    AuthService? auth,
    CloudSaveStore? cloudSave,
    LeaderboardService? leaderboards,
    Telemetry? telemetry,
    RemoteConfigService? remoteConfig,
    CrashReporting? crashReporting,
    ProgressSync? sync,
  })  : auth = auth ?? NoOpAuthService(),
        cloudSave = cloudSave ?? NoOpCloudSaveStore(),
        leaderboards = leaderboards ?? NoOpLeaderboardService(),
        telemetry = telemetry ?? NoOpTelemetry(),
        remoteConfig = remoteConfig ?? NoOpRemoteConfig(),
        crashReporting = crashReporting ?? NoOpCrashReporting() {
    this.sync = sync ??
        ProgressSync(
          auth: this.auth,
          store: this.cloudSave,
        );
    RemoteOverrides.bind(this.remoteConfig);
  }

  factory LiveServices.noop() => LiveServices();

  AuthService auth;
  CloudSaveStore cloudSave;
  LeaderboardService leaderboards;
  Telemetry telemetry;
  RemoteConfigService remoteConfig;
  CrashReporting crashReporting;
  late ProgressSync sync;

  bool get firebaseReady => auth.isConfigured && cloudSave.isConfigured;

  /// Attempt Firebase + PGS wiring. Never throws; never blocks longer than
  /// [timeout]. Safe when google-services.json is missing.
  static Future<LiveServices> bootstrap({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    final live = LiveServices.noop();
    try {
      await Future.any([
        _tryEnableFirebase(live),
        Future<void>.delayed(timeout),
      ]);
    } catch (_) {}

    // Play Games is independent of Firebase.
    try {
      final pgs = GamesServicesLeaderboards();
      live.leaderboards = pgs;
      unawaited(pgs.signIn());
    } catch (_) {}

    live.sync = ProgressSync(auth: live.auth, store: live.cloudSave);
    RemoteOverrides.bind(live.remoteConfig);
    return live;
  }

  static Future<void> _tryEnableFirebase(LiveServices live) async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
    } catch (_) {
      // No google-services / options — stay on no-ops.
      return;
    }

    try {
      final auth = FirebaseAuthService();
      await auth.start();
      live.auth = auth;
      live.cloudSave = FirestoreCloudSaveStore();
      live.telemetry = FirebaseTelemetry();
      final rc = FirebaseRemoteConfigService();
      await rc.initDefaults();
      unawaited(rc.fetchAndActivate());
      live.remoteConfig = rc;
      RemoteOverrides.bind(rc);
      final crash = FirebaseCrashReporting();
      live.crashReporting = crash;
      _installCrashHandlers(crash);
    } catch (_) {
      // Partial failure → whatever succeeded stays; rest remain no-op.
    }
  }

  static void _installCrashHandlers(CrashReporting crash) {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      unawaited(crash.recordFlutterError(details));
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(crash.recordError(error, stack, fatal: true));
      return true;
    };
  }

  void dispose() {
    sync.dispose();
    unawaited(auth.dispose());
  }
}
