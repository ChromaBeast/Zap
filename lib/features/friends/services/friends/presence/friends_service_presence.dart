part of '../friends_service.dart';

extension FriendsServicePresence on FriendsService {
  Future<void> refreshPresence() async {
    if (_friends.isEmpty) return;
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    // Ensure the RTDB friend mirror exists before any presence reads.
    // The presence rules depend on users/{currentUserId}/friends/{friendId}.
    await _syncRealtimeFriendMirror(userId, _friends);
    _updatePresenceListeners(_friends);
    for (final friend in _friends) {
      final online = await _checkOnlineStatus(friend.friendUserId);
      friend.isOnline.value = online;
    }
  }

  void _updatePresenceListeners(List<Friend> newFriends) {
    final currentIds = newFriends.map((f) => f.friendUserId).toSet();

    // Remove old listeners
    _presenceSubs.keys.toList().forEach((id) {
      if (!currentIds.contains(id)) {
        _presenceSubs[id]?.cancel();
        _presenceSubs.remove(id);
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

  Future<bool> _checkOnlineStatus(String userId) async {
    try {
      final snapshot = await _rtdb.ref('presence/$userId').get();
      if (!snapshot.exists) return false;
      return _isPresenceOnline(snapshot.value as Map?);
    } catch (e) {
      AppResources.log('Error checking online status: $e');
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
    AppResources.log('Presence listener error for $friendUserId '
        '(marking offline): $error');
    _presenceSubs.remove(friendUserId);
    final idx = _friends.indexWhere((f) => f.friendUserId == friendUserId);
    if (idx != -1) {
      _friends[idx].isOnline.value = false;
    }
  }
}
