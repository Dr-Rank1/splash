import '../models/game_models.dart';
import '../services/progress_codec.dart';

/// Persistence for versioned PlayerProgress JSON at `users/{uid}`.
abstract class CloudSaveStore {
  bool get isConfigured;

  Future<PlayerProgress?> load(String uid);
  Future<void> save(String uid, PlayerProgress progress);
}

/// In-memory / discarded store when Firestore is unavailable.
class NoOpCloudSaveStore implements CloudSaveStore {
  @override
  bool get isConfigured => false;

  @override
  Future<PlayerProgress?> load(String uid) async => null;

  @override
  Future<void> save(String uid, PlayerProgress progress) async {}
}

/// Fake store for unit tests.
class FakeCloudSaveStore implements CloudSaveStore {
  FakeCloudSaveStore([Map<String, PlayerProgress>? seed])
      : _docs = {...?seed};

  final Map<String, PlayerProgress> _docs;

  @override
  bool get isConfigured => true;

  @override
  Future<PlayerProgress?> load(String uid) async => _docs[uid];

  @override
  Future<void> save(String uid, PlayerProgress progress) async {
    _docs[uid] = progress;
  }

  Map<String, PlayerProgress> get docs => Map.unmodifiable(_docs);
}

/// Encodes progress for Firestore document payload.
Map<String, dynamic> cloudProgressPayload(PlayerProgress progress) {
  return {
    'updatedAtMs': progress.updatedAtMs,
    'progressJson': ProgressCodec.encode(progress),
  };
}

PlayerProgress? progressFromCloudPayload(Map<String, dynamic>? data) {
  if (data == null) return null;
  final raw = data['progressJson'];
  if (raw is! String || raw.isEmpty) return null;
  return ProgressCodec.tryDecode(raw);
}
