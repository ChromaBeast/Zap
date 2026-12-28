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
      // A warm-up load may already have filled the list for this account;
      // loading it again later would replace live friends with cached rows.
      if (_cacheLoadedForUserId != userId) {
        _friends.clear();
        _cacheLoadedForUserId = null;
      }
      _incomingRequests.clear();
      _outgoingRequests.clear();
      _incomingRequestsLive = false;
      _outgoingRequestsLive = false;
      _friendsLiveForUserId = null;
      _friendsConfirmedByServer = false;
      _clearSearchCaches();
      _protectedCacheUserId = null;
      _visibilityHydratedForUserId = null;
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
    final userId = _auth.currentUser?.uid;
    if (userId == null || _cacheLoadedForUserId == userId) return;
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

    if (_auth.currentUser?.uid != userId) return;
    // The live list wins: a cached row may be a friend removed elsewhere.
    if (_friendsLiveForUserId != userId) _friends.value = newFriends;
    _cacheLoadedForUserId = userId;
    await _hydrateFriendRequestsFromCache();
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
    _friendsConfirmedByServer = false;
    _clearProfileListeners();
  }
}
