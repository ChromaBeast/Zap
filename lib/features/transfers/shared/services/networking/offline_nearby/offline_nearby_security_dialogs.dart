part of 'offline_nearby_service.dart';

extension OfflineNearbySecurityDialogs on OfflineNearbyService {
  String _formatVerificationCode(String code) {
    if (code.length != 6) return code;
    return '${code.substring(0, 3)} ${code.substring(3)}';
  }

  Future<bool> _confirmSenderVerification(
    OfflineNearbyPeer peer,
    _OfflineNearbySecureSession session,
  ) async {
    final result = await Zap.dialog<bool>(
      AppConfirmDialog(
        titleText: AppCopy.text('ui584b2813'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppCopy.text('ui6199fa64', [(peer.displayName).toString()])),
            const SizedBox(height: 18),
            Center(
              child: Text(
                _formatVerificationCode(session.verificationCode),
                style:
                    const TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
              ),
            ),
          ],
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
        titleText: AppCopy.text('ui584b2813'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppCopy.text('ui5455f616', [(senderLabel).toString()])),
            const SizedBox(height: 18),
            Center(
              child: Text(
                _formatVerificationCode(session.verificationCode),
                style:
                    const TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
              ),
            ),
          ],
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
