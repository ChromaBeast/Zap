part of '../friends_service.dart';

extension FriendsServiceRequests on FriendsService {
  /// Send a friend request.
  /// Writes to both subcollections atomically so each side has the full data.
  Future<void> sendFriendRequest(String email) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');

    _isLoading.value = true;
    try {
      Get.log('Searching for user: $email');

      // Resolve target user by email
      var userQuery = await _firestore
          .collectionGroup('public')
          .where('searchableEmail', isEqualTo: email.toLowerCase())
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        userQuery = await _firestore
            .collectionGroup('public')
            .where('email', isEqualTo: email)
            .limit(1)
            .get();
      }

      if (userQuery.docs.isEmpty) {
        throw Exception(
            'User not found. Ask them to open the app to sync their profile.');
      }

      final targetUserId = userQuery.docs.first.data()['uid'] as String? ??
          userQuery.docs.first.reference.parent.parent?.id;
      if (targetUserId == null || targetUserId.isEmpty) {
        throw Exception('User profile is missing a UID.');
      }
      final targetData = userQuery.docs.first.data();

      if (targetUserId == currentUser.uid) {
        throw Exception("You can't send a friend request to yourself.");
      }

      // Already friends? (single-doc read, no index needed)
      final existingFriend = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .collection('friends')
          .doc(targetUserId)
          .get();
      if (existingFriend.exists) {
        throw Exception('Already friends with this user');
      }

      // Already sent a request? Check our own outgoing subcollection
      final existingOutgoing =
          await _outgoingCol(currentUser.uid).doc(targetUserId).get();
      if (existingOutgoing.exists) {
        throw Exception('Friend request already sent');
      }

      // Did they send us one? Check our own incoming subcollection
      final existingIncoming =
          await _incomingCol(currentUser.uid).doc(targetUserId).get();
      if (existingIncoming.exists) {
        throw Exception(
            'This user already sent you a friend request. Check the Requests tab.');
      }

      // Atomic write to both subcollections
      final request = FriendRequest(
        id: targetUserId,
        fromUserId: currentUser.uid,
        fromEmail: currentUser.email ?? '',
        fromDisplayName: currentUser.displayName ?? '',
        toUserId: targetUserId,
        toEmail: targetData['email'] as String? ?? email,
        createdAt: DateTime.now(),
      );

      final batch = _firestore.batch();

      // Recipient gets an incoming request doc (doc ID = sender UID)
      batch.set(
        _incomingCol(targetUserId).doc(currentUser.uid),
        request.toFirestore(),
      );

      // Sender gets an outgoing request doc (doc ID = recipient UID)
      batch.set(
        _outgoingCol(currentUser.uid).doc(targetUserId),
        request.toFirestore(),
      );

      await batch.commit();
      AppToast.success('Friend request sent! 🎉');
    } finally {
      _isLoading.value = false;
    }
  }

  /// Accept an incoming friend request.
  /// Deletes both subcollection docs and adds both users as friends.
  Future<void> acceptFriendRequest(FriendRequest request) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    _isLoading.value = true;
    try {
      final senderProfile = await _firestore
          .collection('users')
          .doc(request.fromUserId)
          .collection('public')
          .doc('profile')
          .get();
      final senderData = senderProfile.data() ?? const <String, dynamic>{};
      final senderEmail =
          (senderData['email'] as String?)?.trim().isNotEmpty == true
              ? (senderData['email'] as String).trim()
              : request.fromEmail;
      final senderDisplayName =
          (senderData['displayName'] as String?)?.trim().isNotEmpty == true
              ? (senderData['displayName'] as String).trim()
              : request.fromDisplayName;

      final batch = _firestore.batch();

      // Remove both request docs
      batch.delete(_incomingCol(currentUser.uid).doc(request.fromUserId));
      batch.delete(_outgoingCol(request.fromUserId).doc(currentUser.uid));

      // Add to both users' friends subcollections
      batch.set(
        _firestore
            .collection('users')
            .doc(currentUser.uid)
            .collection('friends')
            .doc(request.fromUserId),
        {
          'userId': request.fromUserId,
          'email': senderEmail,
          'displayName': senderDisplayName,
          'isFavorite': false,
          'addedAt': FieldValue.serverTimestamp(),
        },
      );

      batch.set(
        _firestore
            .collection('users')
            .doc(request.fromUserId)
            .collection('friends')
            .doc(currentUser.uid),
        {
          'userId': currentUser.uid,
          'email': currentUser.email,
          'displayName': currentUser.displayName ?? '',
          'isFavorite': false,
          'addedAt': FieldValue.serverTimestamp(),
        },
      );

      await batch.commit();
      AppToast.success('Friend request accepted');
    } catch (e) {
      AppToast.error('Failed to accept request', detail: e.toString());
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Reject an incoming friend request — deletes both subcollection docs.
  Future<void> rejectFriendRequest(FriendRequest request) async {
    _isLoading.value = true;
    try {
      final batch = _firestore.batch();
      batch.delete(_incomingCol(request.toUserId).doc(request.fromUserId));
      batch.delete(_outgoingCol(request.fromUserId).doc(request.toUserId));
      await batch.commit();
      AppToast.success('Friend request rejected');
    } catch (e) {
      AppToast.error('Failed to reject request', detail: e.toString());
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Cancel an outgoing friend request — deletes both subcollection docs.
  Future<void> cancelFriendRequest(FriendRequest request) async {
    _isLoading.value = true;
    try {
      final batch = _firestore.batch();
      batch.delete(_outgoingCol(request.fromUserId).doc(request.toUserId));
      batch.delete(_incomingCol(request.toUserId).doc(request.fromUserId));
      await batch.commit();
      AppToast.success('Friend request cancelled');
    } catch (e) {
      AppToast.error('Failed to cancel request', detail: e.toString());
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }
}
