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
    await ensureCallableAuthReady(auth: _auth, requireVerifiedEmail: true);

    _isLoading.value = true;
    try {
      await zapInvokeFunction(_functions, 'BlockUser', {
        'targetUid': targetUserId,
        'email': email.trim(),
        'displayName': displayName.trim(),
      });
      _revokeReceiveTrust(targetUserId);

      _friends.removeWhere((friend) => friend.friendUserId == targetUserId);
      _friendsByDocumentId
          .removeWhere((_, friend) => friend.friendUserId == targetUserId);
      _incomingRequests.removeWhere((req) => req.fromUserId == targetUserId);
      _outgoingRequests.removeWhere((req) => req.toUserId == targetUserId);

      await (_localDb.delete(_localDb.friendsTable)
            ..where((tbl) => tbl.userId.equals(currentUser.uid))
            ..where((tbl) => tbl.friendUserId.equals(targetUserId)))
          .go();

      AppToast.success(AppCopy.text('uif4392052'));
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> unblockUser(String targetUserId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');

    await _blockedCol(currentUser.uid).doc(targetUserId).delete();
    AppToast.success(AppCopy.text('ui33be84c3'));
  }
}
