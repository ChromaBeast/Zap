part of '../friends_service.dart';

extension FriendsServiceRealtimeSync on FriendsService {
  Future<void> _syncRealtimeFriendMirror(
    String userId,
    List<Friend> friends,
  ) async {
    final ref = _rtdb.ref('users/$userId/friends');
    try {
      if (friends.isEmpty) {
        await ref.remove();
        return;
      }

      final next = <String, bool>{
        for (final friend in friends) friend.friendUserId: true,
      };
      await ref.set(next);
    } catch (e) {
      AppResources.log('FriendsService: RTDB friend mirror sync failed: $e');
    }
  }
}
