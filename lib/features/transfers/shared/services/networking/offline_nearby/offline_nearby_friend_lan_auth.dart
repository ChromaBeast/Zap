part of 'offline_nearby_service.dart';

bool isAuthorizedFriendLanSession(
  TransferSessionRecord record, {
  required String senderUid,
  required String senderDeviceId,
  required String recipientUid,
  required String recipientDeviceId,
  required int nowMs,
}) {
  return record.senderUid == senderUid &&
      record.senderDeviceId == senderDeviceId &&
      record.recipientUid == recipientUid &&
      record.recipientDeviceId == recipientDeviceId &&
      record.authorizationMode == TransferAuthorizationMode.friends &&
      record.expiresAt > nowMs &&
      record.status == TransferProgressStatus.pending;
}

class _FriendLanAuthorization {
  const _FriendLanAuthorization({
    required this.secret,
    required this.preaccepted,
    required this.acceptedTransferIds,
  });

  final List<int> secret;
  final bool preaccepted;
  final Set<String>? acceptedTransferIds;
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
    if (senderUid.isEmpty || senderDeviceId.isEmpty || sessionId.isEmpty ||
        currentUid == null || currentDeviceId == null ||
        targetDeviceId != currentDeviceId) {
      return null;
    }
    final snapshot = await FirebaseDatabase.instance
        .ref('transfer_sessions/$senderUid/$sessionId')
        .get();
    if (!snapshot.exists || snapshot.value is! Map) return null;
    final record = TransferSessionRecord.fromMap(snapshot.value as Map);
    if (!isAuthorizedFriendLanSession(
      record,
      senderUid: senderUid,
      senderDeviceId: senderDeviceId,
      recipientUid: currentUid,
      recipientDeviceId: currentDeviceId,
      nowMs: DateTime.now().millisecondsSinceEpoch,
    )) {
      return null;
    }
    try {
      final secret = base64Url.decode(record.lanSecret ?? '');
      if (secret.length != 32) return null;
      return _FriendLanAuthorization(
        secret: secret,
        preaccepted: record.friendRequestId?.isNotEmpty == true,
        acceptedTransferIds: record.lanAcceptedTransferIds?.toSet(),
      );
    } on FormatException {
      return null;
    }
  }
}
