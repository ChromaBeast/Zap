part of '../friends_service.dart';

extension FriendsServiceManagement on FriendsService {
  /// Remove a friend from both users' friends subcollections.
  Future<void> removeFriend(Friend friend) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    _isLoading.value = true;
    try {
      final batch = _firestore.batch();
      batch.delete(
        _firestore
            .collection('users')
            .doc(currentUser.uid)
            .collection('friends')
            .doc(friend.friendUserId),
      );
      batch.delete(
        _firestore
            .collection('users')
            .doc(friend.friendUserId)
            .collection('friends')
            .doc(currentUser.uid),
      );
      await batch.commit();

      await (_localDb.delete(_localDb.friendsTable)
            ..where((tbl) => tbl.id.equals(friend.id)))
          .go();

      AppToast.success('Friend removed');
    } catch (e) {
      AppToast.error('Failed to remove friend', detail: e.toString());
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Toggle favorite status for a friend.
  Future<void> toggleFavorite(Friend friend) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .collection('friends')
          .doc(friend.friendUserId)
          .update({'isFavorite': !friend.isFavorite});
    } catch (e) {
      AppToast.error('Failed to update favourite', detail: e.toString());
      rethrow;
    }
  }

  /// One-time friends list fetch (for cases that don't need a live stream).
  Future<List<Friend>> getFriends() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('friends')
          .get();

      final futures = snapshot.docs.map((doc) async {
        final data = doc.data();
        final friendUserId = data['userId'] as String;
        final friend = Friend(
          id: doc.id,
          userId: userId,
          friendUserId: friendUserId,
          friendEmail: data['email'] as String,
          friendDisplayName: data['displayName'] as String? ?? '',
          isFavorite: data['isFavorite'] as bool? ?? false,
          addedAt: (data['addedAt'] as Timestamp).toDate(),
        );
        
        // Use cached online status if available to avoid N+1 queries
        final existing = _friends.firstWhereOrNull((f) => f.friendUserId == friendUserId);
        if (existing != null) {
          friend.isOnline.value = existing.isOnline.value;
        } else {
          friend.isOnline.value = await _checkOnlineStatus(friendUserId);
        }
        
        return friend;
      });

      return await Future.wait(futures);
    } catch (e) {
      Get.log('Error getting friends: $e');
      return [];
    }
  }
}
