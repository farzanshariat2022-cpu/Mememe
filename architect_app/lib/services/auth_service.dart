// lib/services/auth_service.dart
//
// Thin wrapper around Firebase Auth. Since this app is single-user
// (Farzan only), we keep this deliberately simple: email/password only,
// no sign-up flow exposed in the UI (the account is created once,
// either via the Firebase console or the one-time bootstrap below).

import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  /// One-time bootstrap to create Farzan's single account.
  /// Call this manually once (e.g. from a temporary debug button),
  /// then remove/disable it. Cheaper and simpler than building a
  /// public sign-up screen for an app meant for exactly one person.
  Future<UserCredential> bootstrapCreateAccount(
      String email, String password) {
    return _auth.createUserWithEmailAndPassword(
        email: email, password: password);
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }
}
