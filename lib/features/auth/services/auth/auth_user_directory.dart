part of 'auth_service.dart';

/// Creates or updates the user's directory docs; createdAt is set once.
///
/// Only a verified email is written to `searchableEmail`, so an account that
/// typed someone else's address cannot be found under it.
Future<void> _writeUserDirectory(FirebaseFirestore firestore, User user) async {
  final searchable = await _searchableEmailFor(user);
  final ref = firestore.collection('users').doc(user.uid);
  final publicRef = ref.collection('public').doc('profile');
  final snap = await ref.get();
  final existingData = snap.data();
  // Only fill in defaults the account does not have yet. An offline cache can
  // lack a choice made on another device, so only the server's copy counts.
  final fromServer = !snap.metadata.isFromCache;
  final privacyDefaults = <String, Object?>{
    if (fromServer &&
        (existingData?['visibility'] as String?)?.trim().isNotEmpty != true)
      'visibility': 'discoverable_by_exact_email',
    if (fromServer && existingData?['acceptsInvites'] is! bool)
      'acceptsInvites': true,
  };
  final Map<String, Object?> data = {
    'uid': user.uid,
    'email': user.email,
    if (searchable.write) 'searchableEmail': searchable.value,
    'displayName': user.displayName ?? '',
    'photoURL': user.photoURL,
    ...privacyDefaults,
    'updatedAt': FieldValue.serverTimestamp(),
  };
  if (fromServer && !snap.exists) {
    data['createdAt'] = FieldValue.serverTimestamp();
  }
  // Others can read the public profile: no email, and clear any older copy.
  final publicData = <String, Object?>{
    'uid': user.uid,
    'email': FieldValue.delete(),
    'searchableEmail': FieldValue.delete(),
    'displayName': user.displayName ?? '',
    'photoURL': user.photoURL,
    ...privacyDefaults,
    'updatedAt': FieldValue.serverTimestamp(),
  };
  final batch = firestore.batch();
  batch.set(ref, data, SetOptions(merge: true));
  batch.set(publicRef, publicData, SetOptions(merge: true));
  await batch.commit();
}

/// The rules accept a searchable email only from a token that says it is
/// verified, so refresh a stale token first. If that fails, leave the field
/// as it is rather than risk a rejected write.
Future<({bool write, String? value})> _searchableEmailFor(User user) async {
  final email = user.email?.toLowerCase();
  if (email == null || user.isAnonymous || !user.emailVerified) {
    return (write: true, value: null);
  }
  try {
    await user.getIdToken(true);
    return (write: true, value: email);
  } catch (e) {
    Zap.log('Kept searchable email unchanged: ${e.runtimeType}');
    return (write: false, value: null);
  }
}
