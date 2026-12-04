part of '../friends_service.dart';

extension FriendsServiceDiscoveryPreferences on FriendsService {
  Future<FriendDiscoveryPreferences> loadDiscoveryPreferences() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      return const FriendDiscoveryPreferences(
        visibility: FriendDiscoveryVisibility.discoverableByExactEmail,
        acceptsInvites: true,
      );
    }

    final box = GetStorage();
    final cacheKey = 'zap_discovery_prefs_${currentUser.uid}';
    final cached = box.read<Map>(cacheKey);
    if (cached != null) {
      unawaited(_fetchAndCacheDiscoveryPreferences(currentUser.uid, cacheKey));
      return FriendDiscoveryPreferences.fromFirestore(
        Map<String, dynamic>.from(cached),
      );
    }

    return _fetchAndCacheDiscoveryPreferences(currentUser.uid, cacheKey);
  }

  Future<FriendDiscoveryPreferences> _fetchAndCacheDiscoveryPreferences(
    String uid,
    String cacheKey,
  ) async {
    try {
      final snapshot = await _firestore.collection('users').doc(uid).get();
      final prefs = FriendDiscoveryPreferences.fromFirestore(snapshot.data());
      GetStorage().write(cacheKey, prefs.toMap());
      return prefs;
    } catch (_) {
      return const FriendDiscoveryPreferences(
        visibility: FriendDiscoveryVisibility.discoverableByExactEmail,
        acceptsInvites: true,
      );
    }
  }

  Future<void> updateDiscoveryPreferences(
    FriendDiscoveryPreferences preferences,
  ) async {
    final currentUser = _auth.currentUser;
    if (currentUser != null) {
      GetStorage().write(
        'zap_discovery_prefs_${currentUser.uid}',
        preferences.toMap(),
      );
    }
    await _mergeDiscoveryPrefs({
      'visibility': preferences.visibility.firestoreValue,
      'acceptsInvites': preferences.acceptsInvites,
      'shareOnlineStatus': preferences.shareOnlineStatus,
      'handleSearchEnabled': preferences.handleSearchEnabled,
    });
  }

  /// Persists only the online-status preference, so callers that do not hold a
  /// full [FriendDiscoveryPreferences] cannot clobber visibility or invites.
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
    // The public profile never holds an email; clear any older copy so the
    // write is allowed.
    batch.set(
      publicRef,
      {
        ...updates,
        'email': FieldValue.delete(),
        'searchableEmail': FieldValue.delete(),
      },
      SetOptions(merge: true),
    );
    await batch.commit();
  }
}
