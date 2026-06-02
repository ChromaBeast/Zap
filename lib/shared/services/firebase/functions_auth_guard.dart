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

  if (requireVerifiedEmail) {
    await user.reload();
  }

  final refreshedUser = firebaseAuth.currentUser;
  if (refreshedUser == null) {
    throw StateError('No authenticated Firebase user for callable function.');
  }

  if (requireVerifiedEmail && !refreshedUser.emailVerified) {
    throw StateError('Email must be verified before calling this function.');
  }

  // Force-refresh so the next callable includes an up-to-date ID token.
  await refreshedUser.getIdToken(true);
}
