part of '../friends_service.dart';

extension FriendsServiceManagement on FriendsService {
  /// "Always accept" ends with the friendship, so befriending the same person
  /// again later does not bring it back unasked. The list lives in storage,
  /// which every instance of the service reads.
  void _revokeReceiveTrust(String friendUserId) =>
      ReceivePreferencesService().setFriendAutoAccept(friendUserId, false);

  /// Remove a friend from both users' friends subcollections.
  Future<void> removeFriend(Friend friend) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;
    await ensureCallableAuthReady(auth: _auth, requireVerifiedEmail: true);

    _isLoading.value = true;
    try {
      await zapInvokeFunction(
          _functions, 'RemoveFriend', {'friendUid': friend.friendUserId});
      _revokeReceiveTrust(friend.friendUserId);

      await (_localDb.delete(_localDb.friendsTable)
            ..where((tbl) => tbl.userId.equals(currentUser.uid))
            ..where((tbl) => tbl.friendUserId.equals(friend.friendUserId)))
          .go();

      AppToast.success(AppCopy.text('ui8e251a0d'));
    } catch (e) {
      AppToast.error(AppCopy.text('ui83750471'),
          detail: ErrorFeedbackMapper.toastDetail(e));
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
          .doc(friend.id)
          .update({'isFavorite': !friend.isFavorite});
    } catch (e) {
      AppToast.error(AppCopy.text('uia12c6979'),
          detail: ErrorFeedbackMapper.toastDetail(e));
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
        final existing =
            _friends.firstWhereOrNull((f) => f.friendUserId == friendUserId);
        if (existing != null) {
          friend.isOnline.value = existing.isOnline.value;
        } else {
          friend.isOnline.value = await _checkOnlineStatus(friendUserId);
        }

        return friend;
      });

      return await Future.wait(futures);
    } catch (e) {
      Zap.log('Error getting friends: $e');
      return [];
    }
  }
}
