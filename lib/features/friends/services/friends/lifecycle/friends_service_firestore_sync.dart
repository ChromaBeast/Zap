part of '../friends_service.dart';

extension FriendsServiceFirestoreSync on FriendsService {
  void _listenToFriendsChanges() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    _friendsSub?.cancel();
    _friendsByDocumentId.clear();
    _friendsConfirmedByServer = false;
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
        // Metadata events say when the server has confirmed a cached list that
        // did not change; only a confirmed list may write the RTDB mirror.
        .snapshots(includeMetadataChanges: true)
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
    final fromCache = snapshot.metadata.isFromCache;
    // An empty offline cache says nothing about the account's friends.
    if (fromCache && snapshot.docs.isEmpty && snapshot.docChanges.isEmpty) {
      return;
    }
    if (!fromCache) {
      _friendsConfirmedByServer = true;
      // Reached the server: retry the visibility read if it failed offline.
      unawaited(hydrateOnlineStatusSharing(userId));
    }
    final previousByUserId = {
      for (final friend in _friends) friend.friendUserId: friend,
    };
    final droppedUserIds = <String>{};
    for (final change in snapshot.docChanges) {
      final friend = change.type == DocumentChangeType.removed
          ? null
          : _friendFromDoc(
              change.doc,
              userId: userId,
              currentEmail: currentEmail,
              previousByUserId: previousByUserId,
            );
      if (friend == null) {
        final dropped = _friendsByDocumentId.remove(change.doc.id);
        if (dropped != null) droppedUserIds.add(dropped.friendUserId);
      } else {
        _friendsByDocumentId[change.doc.id] = friend;
      }
    }

    final newFriends = _friendsByUserId();
    // After a restart an empty server list arrives without any changes.
    if (_friendsLiveForUserId != userId ||
        snapshot.docChanges.isNotEmpty ||
        (!fromCache && newFriends.length != _friends.length)) {
      _friends.value = newFriends;
    }
    _friendsLiveForUserId = userId;
    // Also when the other person ended the friendship, or another device did.
    droppedUserIds
        .difference({for (final friend in newFriends) friend.friendUserId})
        .forEach(_revokeReceiveTrust);
    // Presence rules depend on the mirror, so publish membership first.
    await _syncRealtimeFriendMirror(userId);
    if (_auth.currentUser?.uid != userId ||
        generation != _friendListenerGeneration) {
      return;
    }
    _updateProfileListeners(newFriends);
    _updatePresenceListeners(newFriends);
    await _pruneLocalFriends(
      userId,
      {for (final friend in newFriends) friend.friendUserId},
    );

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

  Friend? _friendFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    required String userId,
    required String? currentEmail,
    required Map<String, Friend> previousByUserId,
  }) =>
      friendFromDocumentData(
        doc.id,
        doc.data(),
        userId: userId,
        currentEmail: currentEmail,
        previousByUserId: previousByUserId,
      );

  List<Friend> _friendsByUserId() =>
      oneFriendPerUser(_friendsByDocumentId.values);
}

/// The friend document [docId] describes, or null when it is empty, has no
/// user, or points back at this account (by uid or email). Keeps the online
/// state and photo of the matching friend in [previousByUserId].
@visibleForTesting
Friend? friendFromDocumentData(
  String docId,
  Map<String, dynamic>? data, {
  required String userId,
  required String? currentEmail,
  required Map<String, Friend> previousByUserId,
}) {
  if (data == null) return null;
  final friendUserId = data['userId'] as String?;
  final friendEmail = data['email'] as String? ?? '';
  if (friendUserId == null ||
      friendUserId.isEmpty ||
      friendUserId == userId ||
      (currentEmail != null &&
          friendEmail.toLowerCase() == currentEmail.toLowerCase())) {
    return null;
  }
  final existing = previousByUserId[friendUserId];
  return Friend(
    id: docId,
    userId: userId,
    friendUserId: friendUserId,
    friendEmail: friendEmail,
    friendDisplayName: data['displayName'] as String? ?? '',
    // Friend documents seldom hold a photo; keep the one from their profile.
    photoUrl: data['photoURL'] as String? ??
        data['photoUrl'] as String? ??
        existing?.photoUrl,
    isFavorite: data['isFavorite'] as bool? ?? false,
    addedAt: (data['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    isOnline: existing?.isOnline.value ?? false,
  );
}

/// One friend per user. A document keyed by the friend's uid wins over a
/// legacy auto-id duplicate; otherwise the first one seen stays.
@visibleForTesting
List<Friend> oneFriendPerUser(Iterable<Friend> friends) {
  final byUserId = <String, Friend>{};
  for (final candidate in friends) {
    final current = byUserId[candidate.friendUserId];
    if (current == null ||
        (candidate.id == candidate.friendUserId &&
            current.id != current.friendUserId)) {
      byUserId[candidate.friendUserId] = candidate;
    }
  }
  return byUserId.values.toList();
}

extension FriendsServiceRealtimeSync on FriendsService {
  /// The mirror grants presence access, so it is written only from a friend
  /// list the server confirmed, never from cached rows.
  Future<void> _syncRealtimeFriendMirror(String userId) async {
    if (!_friendsConfirmedByServer) return;
    final ref = _rtdb.ref('users/$userId/friends');
    final nextIds = {
      for (final friend in _friendsByDocumentId.values) friend.friendUserId,
    };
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
