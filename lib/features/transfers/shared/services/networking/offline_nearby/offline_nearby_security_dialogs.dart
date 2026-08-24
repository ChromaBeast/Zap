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
        titleText: 'Verify nearby device',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Compare this code with ${peer.displayName} before sending.'),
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
        primaryLabel: 'Code matches',
        onPrimary: () => Zap.back(result: true),
        secondaryLabel: 'Cancel',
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
        titleText: 'Verify nearby device',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                'Ask $senderLabel to confirm this code before receiving files.'),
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
        primaryLabel: 'Code matches',
        onPrimary: () {
          session.receiverReady = true;
          Zap.back<void>();
        },
      ),
      barrierDismissible: false,
    );
  }
}
