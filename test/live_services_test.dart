import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/live/auth_service.dart';
import 'package:splash_arcade/live/cloud_save.dart';
import 'package:splash_arcade/live/crash_reporting.dart';
import 'package:splash_arcade/live/leaderboards.dart';
import 'package:splash_arcade/live/live_services.dart';
import 'package:splash_arcade/live/progress_sync.dart';
import 'package:splash_arcade/live/remote_config_service.dart';
import 'package:splash_arcade/live/telemetry.dart';
import 'package:splash_arcade/models/game_models.dart';

void main() {
  group('No-op live services', () {
    test('LiveServices.noop never claims configured backends', () {
      final live = LiveServices.noop();
      expect(live.auth.isConfigured, isFalse);
      expect(live.cloudSave.isConfigured, isFalse);
      expect(live.leaderboards.isConfigured, isFalse);
      expect(live.telemetry.isConfigured, isFalse);
      expect(live.remoteConfig.isConfigured, isFalse);
      expect(live.crashReporting.isConfigured, isFalse);
      expect(live.sync.isActive, isFalse);
    });

    test('NoOpAuth sign-in returns null', () async {
      final auth = NoOpAuthService();
      expect(await auth.signInAnonymously(), isNull);
      expect(await auth.linkGoogle(), isNull);
    });

    test('NoOp cloud save load/save are safe', () async {
      final store = NoOpCloudSaveStore();
      expect(await store.load('uid'), isNull);
      await store.save('uid', PlayerProgress.initial());
    });

    test('NoOp leaderboards and crash are safe', () async {
      final boards = NoOpLeaderboardService();
      expect(await boards.signIn(), isFalse);
      await boards.submitEndless(10);
      await boards.showLeaderboards();
      final crash = NoOpCrashReporting();
      await crash.recordError(Exception('x'), StackTrace.current);
    });
  });

  group('Telemetry consent gating', () {
    test('events ignored without consent', () {
      final t = FakeTelemetry();
      t.levelStart(level: 1, mode: 'campaign');
      expect(t.debugEvents, isEmpty);
      t.setConsent(true);
      t.levelStart(level: 1, mode: 'campaign');
      t.adShown('rewarded');
      t.iapSuccess('pack');
      expect(t.debugEvents, ['level_start', 'ad_shown', 'iap_success']);
    });

    test('revoking consent stops further events', () {
      final t = FakeTelemetry()..setConsent(true);
      t.modeStart('blitz');
      t.setConsent(false);
      t.modeStart('endless');
      expect(t.debugEvents, ['mode_start']);
    });
  });

  group('ProgressSync with fake store', () {
    test('flush writes when signed in', () async {
      final auth = _FakeAuth('u1');
      final store = FakeCloudSaveStore();
      final sync = ProgressSync(auth: auth, store: store, debounce: Duration.zero);
      final p = PlayerProgress.initial().copyWith(coins: 42, updatedAtMs: 1);
      await sync.flushNow(p);
      expect(store.docs['u1']?.coins, 42);
    });

    test('inactive when unsigned', () async {
      final sync = ProgressSync(
        auth: NoOpAuthService(),
        store: FakeCloudSaveStore(),
      );
      expect(sync.isActive, isFalse);
      await sync.flushNow(PlayerProgress.initial());
    });
  });

  group('RemoteOverrides', () {
    test('MemoryRemoteConfig overrides ints', () {
      final rc = MemoryRemoteConfig({
        'ad_interstitial_daily_cap': 3,
      });
      RemoteOverrides.bind(rc);
      expect(rc.intFor('ad_interstitial_daily_cap', 8), 3);
      RemoteOverrides.bind(NoOpRemoteConfig());
    });
  });
}

class _FakeAuth implements AuthService {
  _FakeAuth(this.uid);

  final String uid;

  @override
  bool get isConfigured => true;

  @override
  AuthUser? get currentUser => AuthUser(uid: uid, isAnonymous: true);

  @override
  Stream<AuthUser?> get authStateChanges => const Stream.empty();

  @override
  Future<AuthUser?> signInAnonymously() async => currentUser;

  @override
  Future<AuthUser?> linkGoogle() async => currentUser;

  @override
  Future<void> signOut() async {}

  @override
  Future<void> dispose() async {}
}
