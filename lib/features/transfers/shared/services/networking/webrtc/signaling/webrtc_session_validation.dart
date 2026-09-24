part of '../webrtc_manager.dart';

extension WebRTCSessionValidation on WebRTCManager {
  bool _isRealtimePermissionDenied(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('permission-denied') ||
        message.contains('permission denied') ||
        message.contains('permission_denied');
  }

  Future<bool> _validateSession({
    required String senderUid,
    required String transferId,
    String? recipientDeviceId,
    String? senderDeviceIdFromSignal,
  }) async {
    try {
      final snap =
          await _db.ref('transfer_sessions/$senderUid/$transferId').get();
      if (!snap.exists || snap.value == null) {
        _logTransferState('session_validation_failed_missing_session',
            transferId: transferId, data: {'senderUid': senderUid});
        return false;
      }

      final session = TransferSessionRecord.fromMap(snap.value as Map);
      final recipientUid = session.recipientUid;
      if (recipientUid.isEmpty) {
        _logTransferState('session_validation_failed_missing_recipient',
            transferId: transferId);
        return false;
      }

      final currentUid = (_auth ?? Zap.find<AuthService>()).currentUser?.uid;
      if (currentUid == null || recipientUid != currentUid) {
        _logTransferState('session_validation_failed_wrong_recipient',
            transferId: transferId,
            data: {
              'expectedRecipientUid': recipientUid,
              'currentUid': currentUid,
            });
        return false;
      }

      if (senderUid != currentUid) {
        switch (session.authorizationMode) {
          case TransferAuthorizationMode.nearby:
            if (session.recipientDeviceId.isEmpty) {
              _logTransferState(
                'session_validation_failed_missing_nearby_device',
                transferId: transferId,
                data: {'senderUid': senderUid, 'recipientUid': currentUid},
              );
              return false;
            }
            break;
          case TransferAuthorizationMode.self:
            _logTransferState('session_validation_failed_invalid_self_mode',
                transferId: transferId,
                data: {
                  'senderUid': senderUid,
                  'recipientUid': currentUid,
                });
            return false;
          case TransferAuthorizationMode.friends:
          case TransferAuthorizationMode.unknown:
            final isMutualFriend = await _verifyMutualFriendship(
              senderUid: senderUid,
              currentUid: currentUid,
            );
            if (!isMutualFriend) {
              _logTransferState('session_validation_failed_not_friends',
                  transferId: transferId,
                  data: {
                    'senderUid': senderUid,
                    'recipientUid': currentUid,
                    'authorizationMode': session.authorizationMode,
                  });
              return false;
            }
            break;
        }
      }

      final expiresAt = session.expiresAt;
      if (expiresAt > 0 && DateTime.now().millisecondsSinceEpoch > expiresAt) {
        _logTransferState('session_validation_failed_expired',
            transferId: transferId, data: {'expiresAt': expiresAt});
        return false;
      }

      final allowedRecipientDevice = session.recipientDeviceId;
      if (allowedRecipientDevice.isNotEmpty &&
          recipientDeviceId != null &&
          allowedRecipientDevice != recipientDeviceId) {
        _logTransferState('session_validation_failed_wrong_device',
            transferId: transferId,
            data: {
              'expectedRecipientDevice': allowedRecipientDevice,
              'actualRecipientDevice': recipientDeviceId,
            });
        return false;
      }

      final expectedSenderDevice = session.senderDeviceId;
      if (expectedSenderDevice.isNotEmpty &&
          senderDeviceIdFromSignal != null &&
          expectedSenderDevice != senderDeviceIdFromSignal) {
        _logTransferState('session_validation_failed_wrong_sender_device',
            transferId: transferId,
            data: {
              'expectedSenderDevice': expectedSenderDevice,
              'actualSenderDevice': senderDeviceIdFromSignal,
            });
        return false;
      }

      _logTransferState('session_validation_passed', transferId: transferId);
      return true;
    } catch (e) {
      if (_isRealtimePermissionDenied(e)) {
        Zap.log('WebRTC: session validation permission denied: $e');
        _logTransferState('session_validation_permission_denied',
            transferId: transferId, data: {'error': e.toString()});
        return false;
      }
      Zap.log('WebRTC: Session validation failed: $e');
      _logTransferState('session_validation_exception',
          transferId: transferId, data: {'error': e.toString()});
      return false;
    }
  }

  static final Map<String, DateTime> _verifiedMutualFriendships = {};
  static const Duration _friendshipCacheTtl = Duration(minutes: 15);

  Future<bool> _verifyMutualFriendship({
    required String senderUid,
    required String currentUid,
  }) async {
    final cacheKey = '$senderUid:$currentUid';
    final cachedAt = _verifiedMutualFriendships[cacheKey];
    if (cachedAt != null &&
        DateTime.now().difference(cachedAt) < _friendshipCacheTtl) {
      return true;
    }

    bool recipientHasSender = false;
    if (Zap.isRegistered<FriendsService>()) {
      recipientHasSender =
          Zap.find<FriendsService>().friends.any((f) => f.userId == senderUid);
    }
    if (!recipientHasSender) {
      final recipientFriendSnap =
          await _db.ref('users/$currentUid/friends/$senderUid').get();
      recipientHasSender = recipientFriendSnap.value == true;
    }
    if (!recipientHasSender) return false;

    final senderFriendSnap =
        await _db.ref('users/$senderUid/friends/$currentUid').get();
    final isMutual = senderFriendSnap.value == true;
    if (isMutual) {
      _verifiedMutualFriendships[cacheKey] = DateTime.now();
    }
    return isMutual;
  }
}
