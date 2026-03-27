part of '../friends_service.dart';

extension FriendsServiceRequests on FriendsService {
  /// Send a friend request.
  /// Uses the discovery callable first so visibility and blocking rules are
  /// applied consistently across search, QR add, and direct entry.
  Future<void> sendFriendRequest(String email) async {
    final result = await findPersonByEmail(email);
    if (result.kind == FriendSearchKind.invite) {
      throw Exception(
        'No UniShare account was found for this email. Send an invite instead.',
      );
    }
    if (result.isSelf) {
      throw Exception("You can't send a friend request to yourself.");
    }
    if (result.isFriend) {
      throw Exception('Already friends with this user');
    }
    if (result.hasOutgoingRequest) {
      throw Exception('Friend request already sent');
    }
    if (result.hasIncomingRequest) {
      throw Exception(
        'This user already sent you a friend request. Check the Requests tab.',
      );
    }
    if (!result.acceptsInvites) {
      throw Exception('This person is not accepting new requests right now.');
    }

    final userId = result.userId;
    if (userId == null || userId.isEmpty) {
      throw Exception('User profile is missing a UID.');
    }

    await sendFriendRequestToIdentity(
      targetUserId: userId,
      email: result.email,
      displayName: result.displayName,
    );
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

      batch.delete(_incomingCol(currentUser.uid).doc(request.fromUserId));
      batch.delete(_outgoingCol(request.fromUserId).doc(currentUser.uid));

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

  /// Reject an incoming friend request by deleting both subcollection docs.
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

  /// Cancel an outgoing friend request by deleting both subcollection docs.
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
