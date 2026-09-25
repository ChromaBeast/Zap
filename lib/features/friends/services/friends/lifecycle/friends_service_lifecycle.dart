part of '../friends_service.dart';

extension FriendsServiceLifecycle on FriendsService {
  void ensureListening() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    if (_currentUserId != userId) {
      _friendListenerGeneration++;
      _friendsSub?.cancel();
      _friendsSub = null;
      for (final sub in _requestSubs) {
        sub.cancel();
      }
      _requestSubs.clear();
      for (final sub in _presenceSubs.values) {
        sub.cancel();
      }
      _presenceSubs.clear();
      _presenceSnapshots.clear();
      _friendsByDocumentId.clear();
      _clearProfileListeners();
      _friends.clear();
      _incomingRequests.clear();
      _outgoingRequests.clear();
      _protectedCacheUserId = null;
      _visibilityHydratedForUserId = null;
      _cacheLoaded = false;
    }

    if (_friendsSub == null) {
      _listenToFriends();
    }
    if (_requestSubs.isEmpty) {
      _listenToFriendRequests();
    }

    _currentUserId = userId;
    unawaited(_ensureLocalCacheProtected(userId));
    unawaited(hydrateOnlineStatusSharing(userId));
  }

  Future<void> loadCachedFriends() async {
    if (_cacheLoaded) return;
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    await _ensureLocalCacheProtected(userId);

    final rows = await (_localDb.select(_localDb.friendsTable)
          ..where((tbl) => tbl.userId.equals(userId)))
        .get();

    final decryptedRows = await Future.wait(rows.map(_decryptCachedFriendRow));
    final newFriends = decryptedRows.map((row) {
      final existing =
          _friends.firstWhereOrNull((f) => f.friendUserId == row.friendUserId);
      return Friend.fromDrift(row, isOnline: existing?.isOnline.value ?? false);
    }).toList();

    _friends.value = newFriends;
    _hydrateFriendRequestsFromCache();
    _cacheLoaded = true;
  }

  void stopListening() {
    _friendListenerGeneration++;
    _friendsSub?.cancel();
    _friendsSub = null;
    for (final sub in _requestSubs) {
      sub.cancel();
    }
    _requestSubs.clear();
    for (final sub in _presenceSubs.values) {
      sub.cancel();
    }
    _presenceSubs.clear();
    _presenceSnapshots.clear();
    _friendsByDocumentId.clear();
    _clearProfileListeners();
  }
}
