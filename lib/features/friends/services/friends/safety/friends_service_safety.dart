part of '../friends_service.dart';

extension FriendsServiceSafety on FriendsService {
  Future<List<BlockedUser>> getBlockedUsers() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return const [];

    final snapshot = await _blockedCol(currentUser.uid)
        .orderBy('blockedAt', descending: true)
        .get();
    return snapshot.docs.map(BlockedUser.fromFirestore).toList(growable: false);
  }

  Future<void> blockUser({
    required String targetUserId,
    required String email,
    required String displayName,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');
    await ensureCallableAuthReady(requireVerifiedEmail: true);

    _isLoading.value = true;
    try {
      final callable = _functions.httpsCallable('BlockUser');
      await callable.call({
        'targetUid': targetUserId,
        'email': email.trim(),
        'displayName': displayName.trim(),
      });

      _friends.removeWhere((friend) => friend.friendUserId == targetUserId);
      _incomingRequests.removeWhere((req) => req.fromUserId == targetUserId);
      _outgoingRequests.removeWhere((req) => req.toUserId == targetUserId);

      await (_localDb.delete(_localDb.friendsTable)
            ..where((tbl) => tbl.userId.equals(currentUser.uid))
            ..where((tbl) => tbl.friendUserId.equals(targetUserId)))
          .go();

      AppToast.success('User blocked');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> unblockUser(String targetUserId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');

    await _blockedCol(currentUser.uid).doc(targetUserId).delete();
    AppToast.success('User unblocked');
  }
}
