part of 'offline_nearby_service.dart';

bool isAuthorizedFriendLanSession(
  TransferSessionRecord record, {
  required String senderUid,
  required String senderDeviceId,
  required String recipientUid,
  required String recipientDeviceId,
  required int nowMs,
}) =>
    friendLanSessionRejection(
      record,
      senderUid: senderUid,
      senderDeviceId: senderDeviceId,
      recipientUid: recipientUid,
      recipientDeviceId: recipientDeviceId,
      nowMs: nowMs,
    ) ==
    null;

/// Names the first check a friend LAN session fails, or null when it passes.
/// Reasons are fixed codes so logs never carry uids or device ids.
String? friendLanSessionRejection(
  TransferSessionRecord record, {
  required String senderUid,
  required String senderDeviceId,
  required String recipientUid,
  required String recipientDeviceId,
  required int nowMs,
}) {
  if (record.senderUid != senderUid) return 'sender-uid-mismatch';
  if (record.senderDeviceId != senderDeviceId) return 'sender-device-mismatch';
  if (record.recipientUid != recipientUid) return 'recipient-uid-mismatch';
  if (record.recipientDeviceId != recipientDeviceId) {
    return 'recipient-device-mismatch';
  }
  if (record.authorizationMode != TransferAuthorizationMode.friends) {
    return 'mode-${record.authorizationMode}';
  }
  if (record.expiresAt <= nowMs) return 'session-expired';
  if (record.status != TransferProgressStatus.pending) {
    return 'status-${record.status}';
  }
  return null;
}

class _FriendLanAuthorization {
  const _FriendLanAuthorization({
    required this.secret,
    this.friendRequestId,
    this.acceptedTransferIds,
    this.approvedFiles = const [],
  });

  final List<int> secret;

  /// The accepted transfer request the session was created for, if any.
  final String? friendRequestId;

  /// Ids the server recorded as accepted for [friendRequestId].
  final Set<String>? acceptedTransferIds;

  /// What the user saw and approved, from this account's own request record.
  final List<NearbyOfferedFile> approvedFiles;
}

extension OfflineNearbyFriendLanAuth on OfflineNearbyService {
  Future<_FriendLanAuthorization?> _loadFriendLanAuthorization({
    required String senderUid,
    required String senderDeviceId,
    required String targetDeviceId,
    required String sessionId,
  }) async {
    final currentUid = _auth.currentUser?.uid;
    final currentDeviceId = _deviceService.currentDeviceId;
    if (senderUid.isEmpty || senderDeviceId.isEmpty || sessionId.isEmpty) {
      return _refuseFriendLan('missing-sender-fields');
    }
    if (currentUid == null || currentDeviceId == null) {
      return _refuseFriendLan('receiver-not-signed-in');
    }
    if (targetDeviceId != currentDeviceId) {
      return _refuseFriendLan('target-device-mismatch');
    }
    final snapshot = await FirebaseDatabase.instance
        .ref('transfer_sessions/$senderUid/$sessionId')
        .get();
    if (!snapshot.exists || snapshot.value is! Map) {
      return _refuseFriendLan('session-not-found');
    }
    final record = TransferSessionRecord.fromMap(snapshot.value as Map);
    final rejection = friendLanSessionRejection(
      record,
      senderUid: senderUid,
      senderDeviceId: senderDeviceId,
      recipientUid: currentUid,
      recipientDeviceId: currentDeviceId,
      nowMs: DateTime.now().millisecondsSinceEpoch,
    );
    if (rejection != null) return _refuseFriendLan(rejection);
    try {
      final secret = base64Url.decode(record.lanSecret ?? '');
      if (secret.length != 32) return _refuseFriendLan('bad-lan-secret');
      final requestId = record.friendRequestId;
      if (requestId == null || requestId.isEmpty) {
        return _FriendLanAuthorization(secret: secret);
      }
      return _FriendLanAuthorization(
        secret: secret,
        friendRequestId: requestId,
        acceptedTransferIds: record.lanAcceptedTransferIds?.toSet(),
        approvedFiles: await _loadApprovedFriendFiles(
          requestId,
          senderUid: senderUid,
          currentUid: currentUid,
          currentDeviceId: currentDeviceId,
        ),
      );
    } on FormatException {
      return _refuseFriendLan('bad-lan-secret');
    }
  }

  /// Reads the files the user approved from their own copy of the request.
  /// Nothing found (it is removed soon after) just means the user is asked.
  Future<List<NearbyOfferedFile>> _loadApprovedFriendFiles(
    String friendRequestId, {
    required String senderUid,
    required String currentUid,
    required String currentDeviceId,
  }) async {
    try {
      final snapshot = await FirebaseDatabase.instance
          .ref('users/$currentUid/transfer_requests/$friendRequestId')
          .get();
      final value = snapshot.value;
      if (value is! Map) return const [];
      return approvedFriendFiles(
        TransferRequest.fromMap(friendRequestId, value),
        senderUid: senderUid,
        deviceId: currentDeviceId,
      );
    } on Object catch (error) {
      Zap.log('OfflineNearby: approved files unavailable '
          '(${error.runtimeType})');
      return const [];
    }
  }

  /// Uses up the user's approval for [files]: true once, and only when every
  /// file is exactly one they approved. Otherwise the offer gets the prompt.
  Future<bool> _takeFriendApproval(
    _OfflineNearbySecureSession session,
    List<_OfflineNearbyRequestFile> files,
  ) async {
    final authorization = session.friendAuthorization;
    final friendRequestId = authorization?.friendRequestId;
    if (authorization == null || friendRequestId == null) return false;
    final offered = [
      for (final file in files)
        NearbyOfferedFile(
          transferId: file.transferId,
          fileName: file.fileName,
          size: file.fileSize,
          relativePath: file.relativePath,
        ),
    ];
    if (!matchesFriendApproval(offered, authorization.approvedFiles)) {
      Zap.log('OfflineNearby: offer differs from the approved files, asking');
      return false;
    }
    return _markFriendIdsUsed([
      for (final file in files) 'approval:$friendRequestId:${file.transferId}',
    ]);
  }

  /// Friend sessions outlive an app restart, so what they used does too.
  NearbyUsedIds get _friendUsedIds =>
      _loadedFriendUsedIds ??= NearbyUsedIds.fromJson(
          _storage.read<dynamic>(OfflineNearbyService._friendUsedIdsKey));

  /// Completes only once the ids are saved, so an app that dies right after
  /// still knows them. Throws when they cannot be, which refuses the request.
  Future<bool> _markFriendIdsUsed(Iterable<String> ids) async {
    if (!_friendUsedIds.addAll(ids)) return false;
    await writeAndWaitForStorage(_storage,
        OfflineNearbyService._friendUsedIdsKey, _friendUsedIds.toJson());
    return true;
  }

  /// Refuses a [requestId] handled before. Its keys are fixed by the id, so a
  /// second request with it can only be a recording of the first.
  void _refuseRepeatedRequest(String requestId, {required bool friend}) {
    // Every id is remembered for a day, so its length has to be bounded.
    if (requestId.length > maxNearbyTransferIdLength) {
      throw const _OfflineNearbyRequestRefused('invalid-request');
    }
    if (_secureSessions.containsKey(requestId) ||
        _usedRequestIds.contains(requestId) ||
        (friend && _friendUsedIds.contains('request:$requestId'))) {
      throw const _OfflineNearbyRequestRefused('duplicate-request');
    }
  }

  /// Remembers a request that decrypted, before its user is asked. Refuses it
  /// when another copy got there first.
  Future<void> _markRequestHandled(
    String requestId, {
    required bool friend,
  }) async {
    if (!_usedRequestIds.addAll([requestId]) ||
        (friend && !await _markFriendIdsUsed(['request:$requestId']))) {
      throw const _OfflineNearbyRequestRefused('duplicate-request');
    }
  }

  _FriendLanAuthorization? _refuseFriendLan(String reason) {
    Zap.log('OfflineNearby: friend LAN session refused ($reason)');
    return null;
  }
}
