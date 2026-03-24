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
    final result = await Get.dialog<bool>(
      AppConfirmDialog(
        titleText: 'Verify Nearby Device',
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
                    const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        primaryLabel: 'Code Matches',
        onPrimary: () => Get.back(result: true),
        secondaryLabel: 'Cancel',
        onSecondary: () => Get.back(result: false),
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
    if (Get.isDialogOpen ?? false) return;
    await Get.dialog<void>(
      AppConfirmDialog(
        titleText: 'Verify Nearby Device',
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
                    const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        primaryLabel: 'Code Matches',
        onPrimary: () {
          session.receiverReady = true;
          Get.back<void>();
        },
      ),
      barrierDismissible: false,
    );
  }
}
