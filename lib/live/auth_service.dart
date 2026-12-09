import 'dart:async';

/// Signed-in identity for cloud save / Play Games.
class AuthUser {
  const AuthUser({
    required this.uid,
    this.isAnonymous = true,
    this.displayName,
    this.isGoogleLinked = false,
  });

  final String uid;
  final bool isAnonymous;
  final String? displayName;
  final bool isGoogleLinked;
}

/// Optional auth backend. Always safe when Firebase is missing.
abstract class AuthService {
  bool get isConfigured;
  AuthUser? get currentUser;
  Stream<AuthUser?> get authStateChanges;

  Future<AuthUser?> signInAnonymously();
  Future<AuthUser?> linkGoogle();
  Future<void> signOut();
  Future<void> dispose();
}

/// No-op auth used when Firebase is absent or init failed.
class NoOpAuthService implements AuthService {
  @override
  bool get isConfigured => false;

  @override
  AuthUser? get currentUser => null;

  @override
  Stream<AuthUser?> get authStateChanges => const Stream.empty();

  @override
  Future<AuthUser?> signInAnonymously() async => null;

  @override
  Future<AuthUser?> linkGoogle() async => null;

  @override
  Future<void> signOut() async {}

  @override
  Future<void> dispose() async {}
}
