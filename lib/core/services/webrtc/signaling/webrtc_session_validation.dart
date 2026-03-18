part of '../webrtc_manager.dart';

extension WebRTCSessionValidation on WebRTCManager {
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

      final data = Map<String, dynamic>.from(snap.value as Map);
      final recipientUid = data['recipientUid'] as String?;
      if (recipientUid == null) {
        _logTransferState('session_validation_failed_missing_recipient',
            transferId: transferId);
        return false;
      }

      final currentUid = (_auth ?? Get.find<AuthService>()).currentUser?.uid;
      if (currentUid == null || recipientUid != currentUid) {
        _logTransferState('session_validation_failed_wrong_recipient',
            transferId: transferId,
            data: {
              'expectedRecipientUid': recipientUid,
              'currentUid': currentUid,
            });
        return false;
      }

      final expiresAt = data['expiresAt'] as int? ?? 0;
      if (expiresAt > 0 && DateTime.now().millisecondsSinceEpoch > expiresAt) {
        _logTransferState('session_validation_failed_expired',
            transferId: transferId, data: {'expiresAt': expiresAt});
        return false;
      }

      final allowedRecipientDevice = data['recipientDeviceId'] as String?;
      if (allowedRecipientDevice != null &&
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

      final expectedSenderDevice = data['senderDeviceId'] as String?;
      if (expectedSenderDevice != null &&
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
      Get.log('WebRTC: Session validation failed: $e');
      _logTransferState('session_validation_exception',
          transferId: transferId, data: {'error': e.toString()});
      return false;
    }
  }
}
