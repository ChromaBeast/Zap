part of 'offline_nearby_service.dart';

extension OfflineNearbySecurityDialogs on OfflineNearbyService {
  Future<bool> _confirmSenderVerification(
    OfflineNearbyPeer peer,
    _OfflineNearbySecureSession session,
  ) async {
    final result = await Zap.dialog<bool>(
      AppConfirmDialog(
        title: VerificationDialogTitle(
          title: AppCopy.text('ui584b2813'),
        ),
        content: VerificationCodeBody(
          message: AppCopy.text('ui6199fa64', [peer.displayName]),
          code: session.verificationCode ?? '',
        ),
        primaryLabel: AppCopy.text('uie526e4a9'),
        onPrimary: () => Zap.back(result: true),
        secondaryLabel: AppCopy.text('ui35afca3b'),
        onSecondary: () => Zap.back(result: false),
      ),
      barrierDismissible: false,
    );
    return result ?? false;
  }

  Future<void> _showReceiverVerification(
    String senderLabel,
    _OfflineNearbySecureSession session,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 16));
    // Another dialog may be open; wait briefly, then stack on top. Returning
    // silently left the sender's confirm to time out with no code shown.
    await waitForDialogSlot(isDialogOpen: () => Zap.isDialogOpen ?? false);
    await Zap.dialog<void>(
      AppConfirmDialog(
        title: VerificationDialogTitle(
          title: AppCopy.text('ui584b2813'),
        ),
        content: VerificationCodeBody(
          message: AppCopy.text('ui5455f616', [senderLabel]),
          code: session.verificationCode ?? '',
        ),
        primaryLabel: AppCopy.text('uie526e4a9'),
        onPrimary: () {
          session.receiverReady = true;
          Zap.back<void>();
        },
        // The codes differ: someone may be in between, so nothing is kept.
        secondaryLabel: AppCopy.text('uicb4844e6'),
        onSecondary: () {
          Zap.back<void>();
          unawaited(_rejectNearbyVerification(session));
        },
      ),
      barrierDismissible: false,
    );
  }

  /// The receiver saw a different code. Nothing from this request is kept,
  /// and the sender's confirm is answered with verification-rejected.
  Future<void> _rejectNearbyVerification(
    _OfflineNearbySecureSession session,
  ) async {
    session.receiverRejected = true;
    final requestId = session.requestId;
    final accepted = _acceptedRequests[requestId];
    if (accepted != null) {
      for (final file in accepted.files.values.toList(growable: false)) {
        session.markTransferCancelled(file.transferId,
            actor: 'receiver', reason: 'verification-rejected');
        await _performNearbyIncomingCancel(
            requestId: requestId, accepted: accepted, file: file);
      }
      _acceptedRequests.remove(requestId);
    }
    _secureSessions[requestId] = session;
  }
}
