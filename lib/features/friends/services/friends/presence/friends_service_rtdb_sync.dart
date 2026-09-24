part of '../friends_service.dart';

extension FriendsServiceRealtimeSync on FriendsService {
  Future<void> _syncRealtimeFriendMirror(
    String userId,
    List<Friend> friends,
  ) async {
    final ref = _rtdb.ref('users/$userId/friends');
    final nextIds = friends.map((friend) => friend.friendUserId).toSet();
    final previousIds = _realtimeFriendMirrorIds[userId];
    if (previousIds != null &&
        previousIds.length == nextIds.length &&
        previousIds.containsAll(nextIds)) {
      return;
    }
    try {
      if (previousIds == null) {
        if (nextIds.isEmpty) {
          await ref.remove();
        } else {
          await ref.set({for (final id in nextIds) id: true});
        }
      } else if (nextIds.isEmpty) {
        await ref.remove();
      } else {
        final changes = <String, Object?>{
          for (final id in nextIds.difference(previousIds)) id: true,
          for (final id in previousIds.difference(nextIds)) id: null,
        };
        await ref.update(changes);
      }
      _realtimeFriendMirrorIds[userId] = nextIds;
    } catch (e) {
      Zap.log('FriendsService: RTDB friend mirror sync failed: $e');
    }
  }
}
