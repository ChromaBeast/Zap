part of '../friends_service.dart';

extension FriendsServiceDiscovery on FriendsService {
  Future<FriendSearchResult> findPersonByEmail(String email) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');
    await ensureCallableAuthReady(requireVerifiedEmail: true);

    final normalizedEmail = _normalizeDiscoveryEmail(email);
    if (!AppUtils.isEmail(normalizedEmail)) {
      throw Exception('Please enter a valid email address');
    }

    final callable = _functions.httpsCallable('FindPeopleByEmail');
    final result = await callable.call({'email': normalizedEmail});
    return FriendSearchResult.fromCallable(
      (result.data as Map?) ?? const <String, dynamic>{},
    );
  }

  Future<void> sendFriendRequestToIdentity({
    String? targetUserId,
    required String email,
    required String displayName,
    String? lookupToken,
  }) async {
    if (_auth.currentUser == null) throw Exception('Not authenticated');
    await ensureCallableAuthReady(requireVerifiedEmail: true);

    _isLoading.value = true;
    try {
      final callable = _functions.httpsCallable('SendFriendRequest');
      final payload = <String, dynamic>{
        if (lookupToken != null && lookupToken.isNotEmpty)
          'lookupToken': lookupToken,
        if (targetUserId != null && targetUserId.isNotEmpty)
          'targetUid': targetUserId,
        'email': email,
        'displayName': displayName,
      };
      await callable.call(payload);
      AppToast.success('Friend request sent');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<FriendDiscoveryPreferences> loadDiscoveryPreferences() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      return const FriendDiscoveryPreferences(
        visibility: FriendDiscoveryVisibility.discoverableByExactEmail,
        acceptsInvites: true,
      );
    }

    final snapshot =
        await _firestore.collection('users').doc(currentUser.uid).get();
    return FriendDiscoveryPreferences.fromFirestore(snapshot.data());
  }

  Future<void> updateDiscoveryPreferences(
    FriendDiscoveryPreferences preferences,
  ) async {
    await _mergeDiscoveryPrefs({
      'visibility': preferences.visibility.firestoreValue,
      'acceptsInvites': preferences.acceptsInvites,
      'shareOnlineStatus': preferences.shareOnlineStatus,
    });
  }

  /// Persists only the online-status preference, so callers that do not hold a
  /// full [FriendDiscoveryPreferences] cannot clobber visibility or invites.
  ///
  /// Prefer [FriendsServiceVisibility.setOnlineStatusSharing], which also
  /// applies the change to the RTDB presence node.
  Future<void> updateOnlineStatusSharing(bool shareOnlineStatus) async {
    await _mergeDiscoveryPrefs({'shareOnlineStatus': shareOnlineStatus});
  }

  /// Merge-writes [values] to `users/{uid}` and its mirrored public profile.
  Future<void> _mergeDiscoveryPrefs(Map<String, dynamic> values) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');

    final updates = <String, dynamic>{
      ...values,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    final rootRef = _firestore.collection('users').doc(currentUser.uid);
    final publicRef = rootRef.collection('public').doc('profile');
    final batch = _firestore.batch();
    batch.set(rootRef, updates, SetOptions(merge: true));
    batch.set(publicRef, updates, SetOptions(merge: true));
    await batch.commit();
  }

  Future<void> recordInvite(String email) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');

    final normalizedEmail = _normalizeDiscoveryEmail(email);
    await _inviteCol(currentUser.uid).doc(normalizedEmail).set({
      'email': email.trim(),
      'normalizedEmail': normalizedEmail,
      'status': 'shared',
      'inviteCount': FieldValue.increment(1),
      'lastInvitedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}

String _normalizeDiscoveryEmail(String email) => email.trim().toLowerCase();
