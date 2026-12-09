import 'dart:async';

import '../models/game_models.dart';
import 'auth_service.dart';
import 'cloud_save.dart';
import 'conflict_resolver.dart';

/// Debounced cloud sync of [PlayerProgress] on pause / after wins.
class ProgressSync {
  ProgressSync({
    required this.auth,
    required this.store,
    this.debounce = const Duration(seconds: 2),
    this.onNeedChoice,
  });

  AuthService auth;
  CloudSaveStore store;
  final Duration debounce;

  /// Invoked when local and remote diverge heavily. Return true to keep local,
  /// false to take remote, null to keep auto-merged preview without writing.
  Future<bool?> Function(PlayerProgress local, PlayerProgress remote)?
      onNeedChoice;

  Timer? _timer;
  PlayerProgress? _pending;
  bool _syncing = false;

  bool get isActive =>
      store.isConfigured && auth.isConfigured && auth.currentUser != null;

  void scheduleUpload(PlayerProgress progress) {
    if (!isActive) return;
    _pending = progress.copyWith(
      updatedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    _timer?.cancel();
    _timer = Timer(debounce, () {
      final p = _pending;
      if (p != null) unawaited(_flush(p));
    });
  }

  Future<void> flushNow(PlayerProgress progress) async {
    _timer?.cancel();
    if (!isActive) return;
    await _flush(
      progress.copyWith(updatedAtMs: DateTime.now().millisecondsSinceEpoch),
    );
  }

  Future<PlayerProgress?> pullAndMerge(PlayerProgress local) async {
    final uid = auth.currentUser?.uid;
    if (uid == null || !store.isConfigured) return null;
    try {
      final remote = await store.load(uid);
      var decision = ConflictResolver.decide(local, remote);
      if (decision.resolution == SyncResolution.choose &&
          remote != null &&
          onNeedChoice != null) {
        final preferLocal = await onNeedChoice!(local, remote);
        if (preferLocal != null) {
          decision = ConflictResolver.decide(
            local,
            remote,
            preferLocal: preferLocal,
          );
        }
      }
      if (decision.resolution == SyncResolution.keepLocal) {
        await store.save(uid, local);
        return null;
      }
      await store.save(uid, decision.merged);
      return decision.merged;
    } catch (_) {
      return null;
    }
  }

  Future<void> _flush(PlayerProgress progress) async {
    final uid = auth.currentUser?.uid;
    if (uid == null || _syncing) return;
    _syncing = true;
    try {
      await store.save(uid, progress);
    } catch (_) {
      // Offline-safe: drop; next pause retries.
    } finally {
      _syncing = false;
    }
  }

  void dispose() {
    _timer?.cancel();
  }
}
