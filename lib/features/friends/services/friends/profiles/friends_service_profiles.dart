part of '../friends_service.dart';

extension FriendsServiceProfiles on FriendsService {
  void _updateProfileListeners(List<Friend> friends) {
    final nextIds = friends.map((friend) => friend.friendUserId).toSet();
    final staleIds = _profileSubs.keys
        .where((friendUserId) => !nextIds.contains(friendUserId))
        .toList(growable: false);
    for (final friendUserId in staleIds) {
      _profileSubs.remove(friendUserId)?.cancel();
    }

    for (final friend in friends) {
      _profileSubs.putIfAbsent(friend.friendUserId, () {
        return _firestore
            .collection('users')
            .doc(friend.friendUserId)
            .collection('public')
            .doc('profile')
            .snapshots()
            .listen((snapshot) async {
          final data = snapshot.data();
          if (data == null) return;

          final idx = _friends.indexWhere(
            (entry) => entry.friendUserId == friend.friendUserId,
          );
          if (idx == -1) return;

          final current = _friends[idx];
          final liveName = (data['displayName'] as String? ?? '').trim();
          final liveEmail = (data['email'] as String? ?? '').trim();
          final livePhotoUrl = data['photoURL'] as String? ?? data['photoUrl'] as String?;
          final nextName =
              liveName.isNotEmpty ? liveName : current.friendDisplayName;
          final nextEmail =
              liveEmail.isNotEmpty ? liveEmail : current.friendEmail;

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
          await _upsertLocalFriend(updated);
          unawaited(_syncFriendDirectoryEntry(updated));
        });
      });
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
    for (final sub in _profileSubs.values) {
      sub.cancel();
    }
    _profileSubs.clear();
  }
}
