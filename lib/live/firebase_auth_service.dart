import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_service.dart';

/// Firebase Auth anonymous + optional Google link.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _google = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _google;
  final _controller = StreamController<AuthUser?>.broadcast();
  StreamSubscription<User?>? _sub;

  Future<void> start() async {
    _sub = _auth.authStateChanges().listen((user) {
      _controller.add(_map(user));
    });
    _controller.add(_map(_auth.currentUser));
  }

  AuthUser? _map(User? user) {
    if (user == null) return null;
    final linkedGoogle = user.providerData
        .any((p) => p.providerId == 'google.com');
    return AuthUser(
      uid: user.uid,
      isAnonymous: user.isAnonymous,
      displayName: user.displayName,
      isGoogleLinked: linkedGoogle,
    );
  }

  @override
  bool get isConfigured => true;

  @override
  AuthUser? get currentUser => _map(_auth.currentUser);

  @override
  Stream<AuthUser?> get authStateChanges => _controller.stream;

  @override
  Future<AuthUser?> signInAnonymously() async {
    try {
      final cred = await _auth.signInAnonymously();
      return _map(cred.user);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AuthUser?> linkGoogle() async {
    try {
      await _google.initialize();
      final account = await _google.authenticate();
      final googleAuth = account.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) return currentUser;
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final user = _auth.currentUser;
      if (user == null) {
        final cred = await _auth.signInWithCredential(credential);
        return _map(cred.user);
      }
      if (user.isAnonymous) {
        final linked = await user.linkWithCredential(credential);
        return _map(linked.user);
      }
      return _map(user);
    } catch (_) {
      return currentUser;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await _google.signOut();
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    await _sub?.cancel();
    await _controller.close();
  }
}
