part of '../friends_service.dart';

extension FriendsServicePresence on FriendsService {
  Future<void> refreshPresence() async {
    if (_friends.isEmpty) return;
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
        _presenceSubs[friendUserId] = _rtdb
            .ref('presence/$friendUserId')
            .onValue
            .listen((event) {
          final data = event.snapshot.value as Map?;
          final isOnline = _isPresenceOnline(data);
          final idx =
              _friends.indexWhere((f) => f.friendUserId == friendUserId);
          if (idx != -1) {
            _friends[idx].isOnline.value = isOnline;
          }
        });
      }
    }
  }

  Future<bool> _checkOnlineStatus(String userId) async {
    try {
      final snapshot = await _rtdb.ref('presence/$userId').get();
      if (!snapshot.exists) return false;
      return _isPresenceOnline(snapshot.value as Map?);
    } catch (e) {
      Get.log('Error checking online status: $e');
      return false;
    }
  }

  bool _isPresenceOnline(Map? data) {
    if (data == null) return false;
    final devices = Map<String, dynamic>.from(data);
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final staleCutoffMs = nowMs - FriendsService._stalePresenceMs;
    return devices.values.any((d) {
      final isOnline = d['isOnline'] == true;
      final lastSeen = d['lastSeen'] as int? ?? 0;
      return isOnline && lastSeen >= staleCutoffMs;
    });
  }

  bool isFriendOnline(String friendUid) {
    final friend =
        _friends.firstWhereOrNull((f) => f.friendUserId == friendUid);
    return friend?.isOnline.value ?? false;
  }
}
