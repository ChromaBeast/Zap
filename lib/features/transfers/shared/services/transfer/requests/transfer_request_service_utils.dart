part of 'transfer_request_service.dart';

extension TransferRequestServiceUtils on TransferRequestService {
  Future<Map<String, String>?> searchUserByEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    // Primary lookup by searchableEmail (lowercased)
    var query = await _firestore
        .collectionGroup('public')
        .where('searchableEmail', isEqualTo: normalized)
        .limit(1)
        .get();

    // Fallback to exact email match if searchableEmail is missing
    if (query.docs.isEmpty) {
      query = await _firestore
          .collectionGroup('public')
          .where('email', isEqualTo: email.trim())
          .limit(1)
          .get();
    }

    if (query.docs.isEmpty) return null;

    final doc = query.docs.first;
    final data = doc.data();
    final uid = (data['uid'] as String?) ?? doc.reference.parent.parent?.id;
    if (uid == null || uid.isEmpty) return null;
    final foundEmail = (data['email'] as String?) ?? email.trim();
    return {
      'uid': uid,
      'email': foundEmail,
    };
  }

  Future<T> _callWithRetry<T>(Future<T> Function() action) async {
    const retryable = {
      'unavailable',
      'deadline-exceeded',
      'internal',
    };
    var attempt = 0;
    var delayMs = 400;
    var didRefreshAfterUnauthenticated = false;

    while (true) {
      try {
        return await action();
      } on FirebaseFunctionsException catch (e) {
        attempt += 1;
        if (e.code == 'unauthenticated' && !didRefreshAfterUnauthenticated) {
          didRefreshAfterUnauthenticated = true;
          Zap.log(
            'TransferRequestService callable returned unauthenticated; '
            'refreshing auth token and retrying once.',
          );
          await _authGuard(requireVerifiedEmail: true);
          continue;
        }
        if (!retryable.contains(e.code) || attempt >= 3) rethrow;
        await Future.delayed(Duration(milliseconds: delayMs));
        delayMs *= 2;
      }
    }
  }
}
