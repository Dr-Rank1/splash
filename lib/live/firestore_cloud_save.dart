import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/game_models.dart';
import 'cloud_save.dart';

/// Firestore `users/{uid}` cloud save.
class FirestoreCloudSaveStore implements CloudSaveStore {
  FirestoreCloudSaveStore({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  bool get isConfigured => true;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Future<PlayerProgress?> load(String uid) async {
    try {
      final snap = await _doc(uid).get().timeout(const Duration(seconds: 5));
      return progressFromCloudPayload(snap.data());
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(String uid, PlayerProgress progress) async {
    try {
      await _doc(uid)
          .set(cloudProgressPayload(progress), SetOptions(merge: true))
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      // Offline / rules — caller stays offline-safe.
    }
  }
}
