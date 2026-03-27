part of '../friends_service.dart';

extension FriendsServiceDiscovery on FriendsService {
  Future<FriendSearchResult> findPersonByEmail(String email) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');

    final normalizedEmail = _normalizeDiscoveryEmail(email);
    if (!GetUtils.isEmail(normalizedEmail)) {
      throw Exception('Please enter a valid email address');
    }

    final callable = _functions.httpsCallable('FindPeopleByEmail');
    final result = await callable.call({'email': normalizedEmail});
    return FriendSearchResult.fromCallable(
      (result.data as Map?) ?? const <String, dynamic>{},
    );
  }

  Future<void> sendFriendRequestToIdentity({
    required String targetUserId,
    required String email,
    required String displayName,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');

    _isLoading.value = true;
    try {
      await _sendFriendRequestToIdentity(
        this,
        currentUser: currentUser,
        targetUserId: targetUserId,
        email: email,
        displayName: displayName,
      );
      AppToast.success('Friend request sent');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<FriendDiscoveryPreferences> loadDiscoveryPreferences() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      return const FriendDiscoveryPreferences(
        visibility: FriendDiscoveryVisibility.discoverableByExactEmail,
        acceptsInvites: true,
      );
    }

    final snapshot =
        await _firestore.collection('users').doc(currentUser.uid).get();
    return FriendDiscoveryPreferences.fromFirestore(snapshot.data());
  }

  Future<void> updateDiscoveryPreferences(
    FriendDiscoveryPreferences preferences,
  ) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');

    final updates = {
      'visibility': preferences.visibility.firestoreValue,
      'acceptsInvites': preferences.acceptsInvites,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    final rootRef = _firestore.collection('users').doc(currentUser.uid);
    final publicRef = rootRef.collection('public').doc('profile');
    final batch = _firestore.batch();
    batch.set(rootRef, updates, SetOptions(merge: true));
    batch.set(publicRef, updates, SetOptions(merge: true));
    await batch.commit();
  }

  Future<void> recordInvite(String email) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');

    final normalizedEmail = _normalizeDiscoveryEmail(email);
    await _inviteCol(currentUser.uid).doc(normalizedEmail).set({
      'email': email.trim(),
      'normalizedEmail': normalizedEmail,
      'status': 'shared',
      'inviteCount': FieldValue.increment(1),
      'lastInvitedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}

Future<void> _sendFriendRequestToIdentity(
  FriendsService service, {
  required User currentUser,
  required String targetUserId,
  required String email,
  required String displayName,
}) async {
  if (targetUserId == currentUser.uid) {
    throw Exception("You can't send a friend request to yourself.");
  }

  final existingFriend = await service._firestore
      .collection('users')
      .doc(currentUser.uid)
      .collection('friends')
      .doc(targetUserId)
      .get();
  if (existingFriend.exists) {
    throw Exception('Already friends with this user');
  }

  final existingOutgoing =
      await service._outgoingCol(currentUser.uid).doc(targetUserId).get();
  if (existingOutgoing.exists) {
    throw Exception('Friend request already sent');
  }

  final existingIncoming =
      await service._incomingCol(currentUser.uid).doc(targetUserId).get();
  if (existingIncoming.exists) {
    throw Exception(
      'This user already sent you a friend request. Check the Requests tab.',
    );
  }

  final request = FriendRequest(
    id: targetUserId,
    fromUserId: currentUser.uid,
    fromEmail: currentUser.email ?? '',
    fromDisplayName: currentUser.displayName ?? '',
    toUserId: targetUserId,
    toEmail: email.trim(),
    createdAt: DateTime.now(),
  );

  final batch = service._firestore.batch();
  batch.set(
    service._incomingCol(targetUserId).doc(currentUser.uid),
    request.toFirestore(),
  );
  batch.set(
    service._outgoingCol(currentUser.uid).doc(targetUserId),
    request.toFirestore(),
  );
  await batch.commit();
}

String _normalizeDiscoveryEmail(String email) => email.trim().toLowerCase();
