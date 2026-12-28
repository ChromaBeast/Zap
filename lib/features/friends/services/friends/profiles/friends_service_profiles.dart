part of '../friends_service.dart';

extension FriendsServiceProfiles on FriendsService {
  static const Duration _profileTtl = Duration(hours: 1);

  void _updateProfileListeners(List<Friend> friends, {bool force = false}) {
    unawaited(_refreshProfiles(friends, force: force));
  }

  Future<void> refreshFriendProfiles({bool force = true}) =>
      _refreshProfiles(_friends, force: force);

  Future<void> _refreshProfiles(
    List<Friend> friends, {
    bool force = false,
  }) async {
    final now = DateTime.now();
    final toFetch = <Friend>[];

    for (final friend in friends) {
      final lastRefreshed = _profileRefreshedAt[friend.friendUserId];
      if (force ||
          lastRefreshed == null ||
          now.difference(lastRefreshed) > _profileTtl) {
        if (!_profileRefreshInFlight.contains(friend.friendUserId)) {
          toFetch.add(friend);
        }
      }
    }

    if (toFetch.isEmpty) return;

    for (final friend in toFetch) {
      _profileRefreshInFlight.add(friend.friendUserId);
    }

    try {
      for (var i = 0; i < toFetch.length; i += 10) {
        final chunk = toFetch.skip(i).take(10);
        await Future.wait(chunk.map((friend) => _fetchProfileDoc(friend)));
      }
    } finally {
      for (final friend in toFetch) {
        _profileRefreshInFlight.remove(friend.friendUserId);
      }
    }
  }

  Future<void> _fetchProfileDoc(Friend friend) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(friend.friendUserId)
          .collection('public')
          .doc('profile')
          .get();

      _profileRefreshedAt[friend.friendUserId] = DateTime.now();
      final data = doc.data();
      if (data == null) return;

      final idx = _friends.indexWhere(
        (entry) => entry.friendUserId == friend.friendUserId,
      );
      if (idx == -1) return;

      final current = _friends[idx];
      final liveName = (data['displayName'] as String? ?? '').trim();
      final liveEmail = (data['email'] as String? ?? '').trim();
      final livePhotoUrl =
          data['photoURL'] as String? ?? data['photoUrl'] as String?;
      final nextName =
          liveName.isNotEmpty ? liveName : current.friendDisplayName;
      final nextEmail = liveEmail.isNotEmpty ? liveEmail : current.friendEmail;

      if (nextName == current.friendDisplayName &&
          nextEmail == current.friendEmail &&
          livePhotoUrl == current.photoUrl) {
        return;
      }

      final updated = current.copyWith(
        friendDisplayName: nextName,
        friendEmail: nextEmail,
        photoUrl: livePhotoUrl,
      );
      _friends[idx] = updated;
      // Keep the live source in step, or the next snapshot drops the photo.
      if (_friendsByDocumentId.containsKey(updated.id)) {
        _friendsByDocumentId[updated.id] = updated;
      }
      await _upsertLocalFriend(updated);
      unawaited(_syncFriendDirectoryEntry(updated));
    } catch (e) {
      Zap.log('Failed to fetch profile for ${friend.friendUserId}: $e');
    }
  }

  Future<void> _syncFriendDirectoryEntry(Friend friend) async {
    await _firestore
        .collection('users')
        .doc(friend.userId)
        .collection('friends')
        .doc(friend.id)
        .set({
      'displayName': friend.friendDisplayName,
      'email': friend.friendEmail,
    }, SetOptions(merge: true));
  }

  void _clearProfileListeners() {
    _profileRefreshInFlight.clear();
    for (final sub in _profileSubs.values) {
      sub.cancel();
    }
    _profileSubs.clear();
  }
}
