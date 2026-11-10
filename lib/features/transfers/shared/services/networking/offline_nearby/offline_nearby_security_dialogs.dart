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
          code: session.verificationCode,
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
    if (Zap.isDialogOpen ?? false) return;
    await Zap.dialog<void>(
      AppConfirmDialog(
        title: VerificationDialogTitle(
          title: AppCopy.text('ui584b2813'),
        ),
        content: VerificationCodeBody(
          message: AppCopy.text('ui5455f616', [senderLabel]),
          code: session.verificationCode,
        ),
        primaryLabel: AppCopy.text('uie526e4a9'),
        onPrimary: () {
          session.receiverReady = true;
          Zap.back<void>();
        },
      ),
      barrierDismissible: false,
    );
  }
}
