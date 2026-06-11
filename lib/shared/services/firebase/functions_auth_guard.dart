import 'package:firebase_auth/firebase_auth.dart';

/// Ensures callable requests have a fresh auth token attached.
Future<void> ensureCallableAuthReady({
  FirebaseAuth? auth,
  bool requireVerifiedEmail = false,
}) async {
  final firebaseAuth = auth ?? FirebaseAuth.instance;
  final user = firebaseAuth.currentUser;
  if (user == null) {
    throw StateError('No authenticated Firebase user for callable function.');
  }

  if (user.isAnonymous) {
    throw StateError('Anonymous users cannot call authenticated functions.');
  }

  // Force-refresh the ID token first so the next callable sends a fresh token.
  await user.getIdToken(true);

  // Reload the user profile so that properties like emailVerified reflect the
  // latest server-side state. getIdToken(true) only refreshes the token — it
  // does NOT update User properties such as emailVerified.
  if (requireVerifiedEmail) {
    await user.reload();
    final refreshedUser = firebaseAuth.currentUser;
    if (refreshedUser == null || !refreshedUser.emailVerified) {
      throw StateError('Email must be verified before calling this function.');
    }
  }
}
