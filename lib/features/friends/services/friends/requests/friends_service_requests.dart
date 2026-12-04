part of '../friends_service.dart';

extension FriendsServiceRequests on FriendsService {
  /// Send a friend request.
  /// Uses the discovery callable first so visibility and blocking rules are
  /// applied consistently across search, QR add, and direct entry.
  Future<void> sendFriendRequest(String email) async {
    final result = await findPersonByEmail(email);
    if (result.kind == FriendSearchKind.invite) {
      throw Exception(
        'No Zap account was found for this email. Send an invite instead.',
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
    final lookupToken = result.lookupToken;
    if ((userId == null || userId.isEmpty) &&
        (lookupToken == null || lookupToken.isEmpty)) {
      throw Exception('User profile is missing a valid identifier.');
    }

    await sendFriendRequestToIdentity(
      targetUserId: userId,
      email: result.email,
      displayName: result.displayName,
      lookupToken: lookupToken,
    );
  }

  /// Accept an incoming friend request.
  /// Uses a callable so both friend docs can be created server-side.
  Future<void> acceptFriendRequest(FriendRequest request) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;
    await ensureCallableAuthReady(auth: _auth, requireVerifiedEmail: true);

    _isLoading.value = true;
    try {
      await zapInvokeFunction(_functions, 'AcceptFriendRequest',
          {'requesterUid': request.fromUserId});
      AppToast.success(AppCopy.text('uid4027991'));
    } catch (e) {
      AppToast.error(AppCopy.text('uid349b94e'),
          detail: ErrorFeedbackMapper.toastDetail(e));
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
      AppToast.success(AppCopy.text('ui3bde9a3a'));
    } catch (e) {
      AppToast.error(AppCopy.text('ui584d551d'),
          detail: ErrorFeedbackMapper.toastDetail(e));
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
      AppToast.success(AppCopy.text('ui84cf15cb'));
    } catch (e) {
      AppToast.error(AppCopy.text('ui266258b4'),
          detail: ErrorFeedbackMapper.toastDetail(e));
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }

  void _hydrateFriendRequestsFromCache() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    try {
      final box = GetStorage();
      final inRaw = box.read<List>('zap_friend_reqs_in_$userId');
      if (inRaw != null && _incomingRequests.isEmpty) {
        _incomingRequests.value = inRaw
            .whereType<Map>()
            .map((m) => FriendRequest.fromJson(Map<String, dynamic>.from(m)))
            .toList();
      }
      final outRaw = box.read<List>('zap_friend_reqs_out_$userId');
      if (outRaw != null && _outgoingRequests.isEmpty) {
        _outgoingRequests.value = outRaw
            .whereType<Map>()
            .map((m) => FriendRequest.fromJson(Map<String, dynamic>.from(m)))
            .toList();
      }
    } catch (e) {
      Zap.log('FriendsService: could not hydrate friend requests: $e');
    }
  }

  void _persistFriendRequests(String userId) {
    try {
      final box = GetStorage();
      box.write(
        'zap_friend_reqs_in_$userId',
        _incomingRequests.map((r) => r.toJson()).toList(),
      );
      box.write(
        'zap_friend_reqs_out_$userId',
        _outgoingRequests.map((r) => r.toJson()).toList(),
      );
    } catch (e) {
      Zap.log('FriendsService: could not persist friend requests: $e');
    }
  }
}
