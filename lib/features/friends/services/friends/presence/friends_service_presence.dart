part of '../friends_service.dart';

extension FriendsServicePresence on FriendsService {
  Future<void> refreshPresence() async {
    if (_friends.isEmpty) return;
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    // Ensure the RTDB friend mirror exists before starting any listeners.
    // The presence rules depend on users/{currentUserId}/friends/{friendId}.
    await _syncRealtimeFriendMirror(userId, _friends);
    _updatePresenceListeners(_friends);
    for (final friend in _friends) {
      friend.isOnline.value = _isPresenceOnline(
        _presenceSnapshots[friend.friendUserId],
      );
    }
  }

  void _updatePresenceListeners(List<Friend> newFriends) {
    final currentIds = newFriends.map((f) => f.friendUserId).toSet();

    // Remove old listeners
    _presenceSubs.keys.toList().forEach((id) {
      if (!currentIds.contains(id)) {
        _presenceSubs[id]?.cancel();
        _presenceSubs.remove(id);
        _presenceSnapshots.remove(id);
      }
    });

    // Add new listeners
    for (final friend in newFriends) {
      final friendUserId = friend.friendUserId;
      if (!_presenceSubs.containsKey(friendUserId)) {
        final presenceStream = _rtdb
            .ref('presence/$friendUserId')
            .onValue
            .handleError((Object error, StackTrace stackTrace) {
          _handlePresenceSubscriptionError(friendUserId, error);
        });

        _presenceSubs[friendUserId] = presenceStream.listen(
          (event) {
            final data = event.snapshot.value as Map?;
            _presenceSnapshots[friendUserId] = data;
            final isOnline = _isPresenceOnline(data);
            final idx =
                _friends.indexWhere((f) => f.friendUserId == friendUserId);
            if (idx != -1) {
              _friends[idx].isOnline.value = isOnline;
            }
          },
          onError: (Object error) {
            _handlePresenceSubscriptionError(friendUserId, error);
          },
          cancelOnError: true,
        );
      }
    }
  }

  /// Fallback for callers that explicitly load a friend outside the live list.
  /// Resume refreshes use the existing listeners and do not call this method.
  Future<bool> _checkOnlineStatus(String userId) async {
    final cached = _presenceSnapshots[userId];
    if (_presenceSubs.containsKey(userId)) return _isPresenceOnline(cached);
    try {
      final snapshot = await _rtdb.ref('presence/$userId').get();
      final data = snapshot.value as Map?;
      _presenceSnapshots[userId] = data;
      return _isPresenceOnline(data);
    } catch (e) {
      Zap.log('Error checking online status: $e');
      return false;
    }
  }

  bool _isPresenceOnline(Map? data) {
    if (data == null) return false;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final staleCutoffMs = nowMs - FriendsService._stalePresenceMs;
    final snapshot = PresenceSnapshot.fromMap(data);
    return snapshot.isAnyDeviceOnline(staleCutoffMs: staleCutoffMs);
  }

  bool isFriendOnline(String friendUid) {
    final friend =
        _friends.firstWhereOrNull((f) => f.friendUserId == friendUid);
    return friend?.isOnline.value ?? false;
  }

  void _handlePresenceSubscriptionError(String friendUserId, Object error) {
    // Treat permission-denied or stale friend-mirror errors as "offline".
    // The subscription is removed so a later refresh can re-subscribe cleanly.
    Zap.log('Presence listener error for $friendUserId '
        '(marking offline): $error');
    _presenceSubs.remove(friendUserId);
    _presenceSnapshots.remove(friendUserId);
    final idx = _friends.indexWhere((f) => f.friendUserId == friendUserId);
    if (idx != -1) {
      _friends[idx].isOnline.value = false;
    }
  }
}
