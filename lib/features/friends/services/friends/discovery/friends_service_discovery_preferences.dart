part of '../friends_service.dart';

extension FriendsServiceDiscoveryPreferences on FriendsService {
  String _discoveryPrefsKey(String uid) => 'zap_discovery_prefs_$uid';

  /// The last known preferences on this device. They may be stale: show them
  /// while the current ones load, but never apply them.
  FriendDiscoveryPreferences? cachedDiscoveryPreferences() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    final cached = GetStorage().read<Map>(_discoveryPrefsKey(uid));
    if (cached == null) return null;
    return FriendDiscoveryPreferences.fromFirestore(
      Map<String, dynamic>.from(cached),
    );
  }

  /// Reads the preferences from Firestore and refreshes the cache. Throws when
  /// they cannot be read, so callers keep what they have instead of taking
  /// permissive defaults for an answer. [fromServer] also refuses Firestore's
  /// own offline copy.
  Future<FriendDiscoveryPreferences> loadDiscoveryPreferences({
    bool fromServer = false,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');
    final snapshot = await _firestore
        .collection('users')
        .doc(currentUser.uid)
        .get(GetOptions(
          source: fromServer ? Source.server : Source.serverAndCache,
        ));
    final preferences =
        FriendDiscoveryPreferences.fromFirestore(snapshot.data());
    unawaited(GetStorage()
        .write(_discoveryPrefsKey(currentUser.uid), preferences.toMap()));
    return preferences;
  }

  /// Saves only the settings passed in, so a stale copy on this device cannot
  /// undo a choice made on another one.
  Future<void> updateDiscoveryPreferences({
    FriendDiscoveryVisibility? visibility,
    bool? acceptsInvites,
    bool? handleSearchEnabled,
  }) =>
      _saveDiscoveryPrefs({
        if (visibility != null) 'visibility': visibility.firestoreValue,
        if (acceptsInvites != null) 'acceptsInvites': acceptsInvites,
        if (handleSearchEnabled != null)
          'handleSearchEnabled': handleSearchEnabled,
      });

  /// Persists only the online-status preference, so callers that do not hold a
  /// full [FriendDiscoveryPreferences] cannot clobber visibility or invites.
  Future<void> updateOnlineStatusSharing(bool shareOnlineStatus) async {
    await _saveDiscoveryPrefs({'shareOnlineStatus': shareOnlineStatus});
  }

  Future<void> _saveDiscoveryPrefs(Map<String, dynamic> values) async {
    final uid = _auth.currentUser?.uid;
    await _mergeDiscoveryPrefs(values);
    // The cache belongs to the account that saved, not to the next one.
    if (uid == null || _auth.currentUser?.uid != uid) return;
    final key = _discoveryPrefsKey(uid);
    final cached = GetStorage().read<Map>(key);
    if (cached == null) return;
    unawaited(GetStorage().write(key, <String, dynamic>{
      ...Map<String, dynamic>.from(cached),
      ...values,
    }));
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
