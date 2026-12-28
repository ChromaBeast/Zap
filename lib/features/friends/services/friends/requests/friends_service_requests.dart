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

  Future<void> _hydrateFriendRequestsFromCache() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    try {
      final inKey = 'zap_friend_reqs_in_$userId';
      final outKey = 'zap_friend_reqs_out_$userId';
      final incoming = await _readCachedRequests(inKey);
      final outgoing = await _readCachedRequests(outKey);
      _protectLegacyRequests(userId, inKey, incoming);
      _protectLegacyRequests(userId, outKey, outgoing);
      // Decrypting takes a moment: the account may have changed, or the live
      // lists may have arrived, and those win.
      if (_auth.currentUser?.uid != userId) return;
      if (!_incomingRequestsLive && _incomingRequests.isEmpty) {
        _incomingRequests.value = incoming;
      }
      if (!_outgoingRequestsLive && _outgoingRequests.isEmpty) {
        _outgoingRequests.value = outgoing;
      }
    } catch (e) {
      Zap.log('FriendsService: could not hydrate friend requests: $e');
    }
  }

  /// Older builds stored the lists as plain JSON: encrypts such a copy, or
  /// removes it when there is no secure storage. Queued, so it never lands on
  /// top of a newer snapshot.
  void _protectLegacyRequests(
    String userId,
    String key,
    List<FriendRequest> requests,
  ) {
    if (GetStorage().read<dynamic>(key) is! List) return;
    _requestCacheQueue = _requestCacheQueue.then((_) async {
      if (GetStorage().read<dynamic>(key) is! List) return;
      await _writeCachedRequests(userId, key, requests);
    });
  }

  /// Reads one cached list, encrypted or from an older build.
  Future<List<FriendRequest>> _readCachedRequests(String key) async {
    Object? raw = GetStorage().read<dynamic>(key);
    if (raw is String) raw = jsonDecode(await _cipher.decryptString(raw));
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) => FriendRequest.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  /// Caches both lists encrypted, one write at a time so an older snapshot
  /// never lands on top of a newer one.
  Future<void> _persistFriendRequests(String userId) =>
      _requestCacheQueue = _requestCacheQueue.then((_) async {
        // A list that has not arrived yet must not blank its cached copy.
        if (_incomingRequestsLive) {
          await _writeCachedRequests(
              userId, 'zap_friend_reqs_in_$userId', _incomingRequests);
        }
        if (_outgoingRequestsLive) {
          await _writeCachedRequests(
              userId, 'zap_friend_reqs_out_$userId', _outgoingRequests);
        }
      });

  Future<void> _writeCachedRequests(
    String userId,
    String key,
    List<FriendRequest> requests,
  ) async {
    try {
      if (_auth.currentUser?.uid != userId) return;
      final encrypted = await _cipher.encryptString(
        jsonEncode([for (final request in requests) request.toJson()]),
      );
      // Sign-out erases the cache; do not write it back afterwards.
      if (_auth.currentUser?.uid != userId) return;
      final value = encrypted.ok ? encrypted.value : null;
      if (value == null) {
        // No secure storage: keep nothing rather than plain emails.
        await GetStorage().remove(key);
      } else {
        await GetStorage().write(key, value);
      }
    } catch (e) {
      Zap.log('FriendsService: could not persist friend requests: $e');
    }
  }
}
