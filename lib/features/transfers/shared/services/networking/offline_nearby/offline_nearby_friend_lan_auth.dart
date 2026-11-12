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
      return _FriendLanAuthorization(
        secret: secret,
        preaccepted: record.friendRequestId?.isNotEmpty == true,
        acceptedTransferIds: record.lanAcceptedTransferIds?.toSet(),
      );
    } on FormatException {
      return _refuseFriendLan('bad-lan-secret');
    }
  }

  _FriendLanAuthorization? _refuseFriendLan(String reason) {
    Zap.log('OfflineNearby: friend LAN session refused ($reason)');
    return null;
  }
}
