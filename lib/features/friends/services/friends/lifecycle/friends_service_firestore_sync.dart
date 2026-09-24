part of '../friends_service.dart';

extension FriendsServiceFirestoreSync on FriendsService {
  void _listenToFriendsChanges() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    _friendsSub?.cancel();
    _friendsByDocumentId.clear();
    final generation = ++_friendListenerGeneration;
    final currentEmail = _auth.currentUser?.email;
    _friendsSub = _firestore
        .collection('users')
        .doc(userId)
        .collection('friends')
        .withConverter<Map<String, dynamic>>(
          fromFirestore: (snapshot, _) => snapshot.data() ?? const {},
          toFirestore: (value, _) => value,
        )
        .snapshots()
        .listen((snapshot) {
      _friendSnapshotQueue = _friendSnapshotQueue
          .then((_) => _applyFriendChanges(
                snapshot,
                userId,
                currentEmail,
                generation,
              ))
          .catchError((Object error, StackTrace stackTrace) {
        Zap.log('FriendsService: friend snapshot update failed: $error');
      });
    });
  }

  Future<void> _applyFriendChanges(
    QuerySnapshot<Map<String, dynamic>> snapshot,
    String userId,
    String? currentEmail,
    int generation,
  ) async {
    if (_auth.currentUser?.uid != userId ||
        generation != _friendListenerGeneration) {
      return;
    }
    final previousByUserId = {
      for (final friend in _friends) friend.friendUserId: friend,
    };
    for (final change in snapshot.docChanges) {
      if (change.type == DocumentChangeType.removed) {
        _friendsByDocumentId.remove(change.doc.id);
        continue;
      }
      final data = change.doc.data();
      if (data == null) {
        _friendsByDocumentId.remove(change.doc.id);
        continue;
      }
      final friendUserId = data['userId'] as String?;
      final friendEmail = data['email'] as String? ?? '';
      if (friendUserId == null ||
          friendUserId.isEmpty ||
          friendUserId == userId ||
          (currentEmail != null &&
              friendEmail.toLowerCase() == currentEmail.toLowerCase())) {
        _friendsByDocumentId.remove(change.doc.id);
        continue;
      }
      final existing = previousByUserId[friendUserId];
      _friendsByDocumentId[change.doc.id] = Friend(
        id: change.doc.id,
        userId: userId,
        friendUserId: friendUserId,
        friendEmail: friendEmail,
        friendDisplayName: data['displayName'] as String? ?? '',
        photoUrl: data['photoURL'] as String? ?? data['photoUrl'] as String?,
        isFavorite: data['isFavorite'] as bool? ?? false,
        addedAt: (data['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        isOnline: existing?.isOnline.value ?? false,
      );
    }

    final byUserId = <String, Friend>{};
    for (final candidate in _friendsByDocumentId.values) {
      final current = byUserId[candidate.friendUserId];
      if (current == null ||
          (candidate.id == candidate.friendUserId &&
              current.id != current.friendUserId)) {
        byUserId[candidate.friendUserId] = candidate;
      }
    }
    final newFriends = byUserId.values.toList();
    _friends.value = newFriends;
    // Presence rules depend on the mirror, so publish membership first.
    await _syncRealtimeFriendMirror(userId, newFriends);
    if (_auth.currentUser?.uid != userId ||
        generation != _friendListenerGeneration) {
      return;
    }
    _updateProfileListeners(newFriends);
    _updatePresenceListeners(newFriends);

    for (final change in snapshot.docChanges) {
      if (change.type == DocumentChangeType.removed) continue;
      final friend = _friendsByDocumentId[change.doc.id];
      if (friend == null) continue;
      final previous = previousByUserId[friend.friendUserId];
      if (previous == null ||
          previous.friendEmail != friend.friendEmail ||
          previous.friendDisplayName != friend.friendDisplayName ||
          previous.isFavorite != friend.isFavorite ||
          previous.addedAt != friend.addedAt) {
        await _upsertLocalFriend(friend);
      }
    }
  }
}
